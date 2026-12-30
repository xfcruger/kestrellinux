#!/bin/bash
set -e

if [ $# -lt 1 ]; then
    echo "Usage: ./import-alpine.sh <alpine-package-name>"
    exit 1
fi

PKG_NAME="$1"
ALPINE_HOST="https://alpinelinux.org"
ALPINE_PATH="/alpine/latest-stable/main/x86_64"
ALPINE_MIRROR="${ALPINE_HOST}${ALPINE_PATH}"

ROOT_DIR="$(pwd)"
mkdir -p "${ROOT_DIR}/repo/packages"

if [ -f "${ROOT_DIR}/repo/packages/${PKG_NAME}.spkg" ]; then
    echo "-> Пакет $PKG_NAME уже есть в repo/packages/, пропускаем."
    exit 0
fi

TMP_DIR=$(mktemp -d)
cd "$TMP_DIR"

echo "=== [1/3] Поиск пакета $PKG_NAME в репозитории Alpine ==="
wget -q "${ALPINE_MIRROR}/APKINDEX.tar.gz"
tar -xzf APKINDEX.tar.gz

APK_VER=$(awk -v pkg="$PKG_NAME" '
    $0 == "P:"pkg { found=1; next }
    found && /^V:/ { print substr($0, 3); exit }
    /^$/ { found=0 }
' APKINDEX)

APK_DESC=$(awk -v pkg="$PKG_NAME" '
    $0 == "P:"pkg { found=1; next }
    found && /^T:/ { print substr($0, 3); exit }
    /^$/ { found=0 }
' APKINDEX)

RAW_DEPS=$(awk -v pkg="$PKG_NAME" '
    $0 == "P:"pkg { found=1; next }
    found && /^D:/ { print substr($0, 3); exit }
    /^$/ { found=0 }
' APKINDEX)

if [ -z "$APK_VER" ]; then
    echo "Ошибка: Пакет '$PKG_NAME' не найден в ветке main Alpine!"
    rm -rf "$TMP_DIR"
    exit 1
fi

RESOLVED_DEPS=""
for dep in $RAW_DEPS; do
    clean_dep=$(echo "$dep" | sed 's/[<>=].*//')
    
    if [[ "$clean_dep" == "musl" || "$clean_dep" == "so:libc.musl-x86_64.so.1" || "$clean_dep" == "/bin/sh" ]]; then
        continue
    fi

    if [[ "$clean_dep" == so:* ]]; then
        provider=$(awk -v target="$clean_dep" '
            /^P:/ { cur_pkg = substr($0, 3) }
            /^p:/ {
                split(substr($0, 3), provides, " ")
                for (i in provides) {
                    sub(/=.*/, "", provides[i])
                    if (provides[i] == target) {
                        print cur_pkg
                        exit
                    }
                }
            }
        ' APKINDEX)
        [ -n "$provider" ] && RESOLVED_DEPS="$RESOLVED_DEPS $provider"
    else
        RESOLVED_DEPS="$RESOLVED_DEPS $clean_dep"
    fi
done

RESOLVED_DEPS=$(echo "$RESOLVED_DEPS" | tr ' ' '\n' | sort -u | xargs)

for dep_pkg in $RESOLVED_DEPS; do
    echo "--> Импорт зависимости '$dep_pkg' для '$PKG_NAME'..."
    cd "$ROOT_DIR"
    "$0" "$dep_pkg"
    cd "$TMP_DIR"
done

APK_FILE="${PKG_NAME}-${APK_VER}.apk"
echo "=== [2/3] Скачивание $APK_FILE ==="
wget --show-progress "${ALPINE_MIRROR}/${APK_FILE}"

mkdir -p unpacked data
tar -xzf "$APK_FILE" -C unpacked 2>/dev/null || true

for dir in bin sbin usr etc lib; do
    [ -d "unpacked/$dir" ] && cp -a "unpacked/$dir" data/
done

cat << EOF > PKGINFO
NAME="$PKG_NAME"
VERSION="$APK_VER"
DESC="$APK_DESC"
DEPS="$RESOLVED_DEPS"
EOF

echo "=== [3/3] Упаковка в ${PKG_NAME}.spkg ==="
OUT_PATH="${ROOT_DIR}/repo/packages/${PKG_NAME}.spkg"
tar -cJf "$OUT_PATH" PKGINFO data

cd "$ROOT_DIR"
rm -rf "$TMP_DIR"

sed -i "/^${PKG_NAME} /d" repo/INDEX 2>/dev/null || true
echo "${PKG_NAME} (${APK_VER}) - ${APK_DESC}" >> repo/INDEX
sort -o repo/INDEX repo/INDEX

echo "=== Готово! Пакет добавлен: $OUT_PATH (зависимости: ${RESOLVED_DEPS:-нет}) ==="
