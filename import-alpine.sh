#!/bin/bash
set -e

if [ $# -lt 1 ]; then
    echo "Usage: ./import-alpine.sh <package-name>"
    exit 1
fi

PKG_NAME="$1"
ALPINE_HOST=$(echo aHR0cHM6Ly9kbC1jZG4uYWxwaW5lbGludXgub3Jn | base64 -d)
BASE_PATH="/alpine/latest-stable"
ARCH="x86_64"

ROOT_DIR="$(pwd)"
mkdir -p "${ROOT_DIR}/repo/packages"

if [ -f "${ROOT_DIR}/repo/packages/${PKG_NAME}.spkg" ]; then
    echo "-> Пакет $PKG_NAME уже есть в repo/packages/, пропускаем."
    exit 0
fi

TMP_DIR=$(mktemp -d)
cd "$TMP_DIR"

echo "=== [1/3] Поиск пакета $PKG_NAME в ветках main и community ==="
FOUND_REPO=""
for REPO in main community; do
    MIRROR="${ALPINE_HOST}${BASE_PATH}/${REPO}/${ARCH}"
    wget -q -O "APKINDEX_${REPO}.tar.gz" "${MIRROR}/APKINDEX.tar.gz"
    mkdir -p "idx_${REPO}"
    tar -xzf "APKINDEX_${REPO}.tar.gz" -C "idx_${REPO}"

    VER=$(awk -v pkg="$PKG_NAME" '
        $0 == "P:"pkg { found=1; next }
        found && /^V:/ { print substr($0, 3); exit }
        /^$/ { found=0 }
    ' "idx_${REPO}/APKINDEX")

    if [ -n "$VER" ]; then
        FOUND_REPO="$REPO"
        APK_VER="$VER"
        break
    fi
done

if [ -z "$FOUND_REPO" ]; then
    echo "Ошибка: Пакет '$PKG_NAME' не найден ни в main, ни в community!"
    rm -rf "$TMP_DIR"
    exit 1
fi

# Объединяем оба индекса для точного поиска зависимостей между ветками
cat idx_main/APKINDEX > FULL_INDEX
[ -f idx_community/APKINDEX ] && cat idx_community/APKINDEX >> FULL_INDEX

APK_DESC=$(awk -v pkg="$PKG_NAME" '
    $0 == "P:"pkg { found=1; next }
    found && /^T:/ { print substr($0, 3); exit }
    /^$/ { found=0 }
' "idx_${FOUND_REPO}/APKINDEX")

RAW_DEPS=$(awk -v pkg="$PKG_NAME" '
    $0 == "P:"pkg { found=1; next }
    found && /^D:/ { print substr($0, 3); exit }
    /^$/ { found=0 }
' "idx_${FOUND_REPO}/APKINDEX")

RESOLVED_DEPS=""
for dep in $RAW_DEPS; do
    clean_dep=$(echo "$dep" | sed 's/[<>=].*//')

    # Пропускаем базовые системные компоненты и интерпретаторы в скриптах
    if [[ "$clean_dep" == "musl" || "$clean_dep" == "so:libc.musl-x86_64.so.1" || "$clean_dep" == "/bin/sh" || "$clean_dep" == "/usr/bin/env" || "$clean_dep" == "/usr/bin/python3" ]]; then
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
        ' FULL_INDEX)
        [ -n "$provider" ] && RESOLVED_DEPS="$RESOLVED_DEPS $provider"
    else
        RESOLVED_DEPS="$RESOLVED_DEPS $clean_dep"
    fi
done

RESOLVED_DEPS=$(echo "$RESOLVED_DEPS" | tr ' ' '\n' | sort -u | xargs)

for dep_pkg in $RESOLVED_DEPS; do
    [ "$dep_pkg" = "$PKG_NAME" ] && continue
    echo "--> Импорт зависимости '$dep_pkg' для '$PKG_NAME'..."
    cd "$ROOT_DIR"
    "$0" "$dep_pkg"
    cd "$TMP_DIR"
done

APK_FILE="${PKG_NAME}-${APK_VER}.apk"
DL_URL="${ALPINE_HOST}${BASE_PATH}/${FOUND_REPO}/${ARCH}/${APK_FILE}"
echo "=== [2/3] Скачивание $APK_FILE (ветка $FOUND_REPO) ==="
wget --show-progress "$DL_URL"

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

echo "=== Готово! Пакет добавлен: $OUT_PATH ==="
