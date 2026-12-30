#!/bin/bash
set -e

DISTRO_NAME="starkylinux"
VERSION="1.1"
ARCH="x64"
ISO_NAME="${DISTRO_NAME}_${VERSION}-${ARCH}.iso"

KERNEL_VER="6.8"
BUSYBOX_VER="1.36.1"

K_HOST="https://kernel.org"
K_PATH="/pub/linux/kernel/v6.x/linux-${KERNEL_VER}.tar.xz"

B_HOST="https://busybox.net"
B_PATH="/downloads/busybox-${BUSYBOX_VER}.tar.bz2"

ALPINE_HOST="https://alpinelinux.org"
ALPINE_PATH="/alpine/latest-stable/main/x86_64"
ALPINE_MIRROR="${ALPINE_HOST}${ALPINE_PATH}"

ROOT_DIR="$(pwd)"
WORK_DIR="${ROOT_DIR}/build"
SRC_DIR="${ROOT_DIR}/downloads"
ISO_DIR="${WORK_DIR}/iso"
INITRAMFS_DIR="${WORK_DIR}/initramfs"

echo "=== [1/6] Подготовка директорий ==="
rm -rf "${WORK_DIR}"
mkdir -p "${SRC_DIR}" "${ISO_DIR}/boot/grub" "${INITRAMFS_DIR}"/{bin,sbin,etc,lib,proc,sys,dev,usr/bin,usr/sbin,usr/share/udhcpc}

echo "=== [2/6] Скачивание и сборка ядра Linux ${KERNEL_VER} ==="
cd "${SRC_DIR}"
if [ ! -f "linux-${KERNEL_VER}.tar.xz" ]; then
    wget --show-progress "${K_HOST}${K_PATH}"
fi

cd "${WORK_DIR}"
tar -xf "${SRC_DIR}/linux-${KERNEL_VER}.tar.xz"
cd "linux-${KERNEL_VER}"

make x86_64_defconfig
scripts/config --enable BLK_DEV_INITRD
scripts/config --disable DEBUG_INFO
make olddefconfig
make -j$(nproc) CC="gcc -std=gnu11" bzImage
cp arch/x86/boot/bzImage "${ISO_DIR}/boot/vmlinuz"

echo "=== [3/6] Сборка статического BusyBox ${BUSYBOX_VER} ==="
cd "${SRC_DIR}"
if [ ! -f "busybox-${BUSYBOX_VER}.tar.bz2" ]; then
    wget --show-progress "${B_HOST}${B_PATH}"
fi

cd "${WORK_DIR}"
tar -xf "${SRC_DIR}/busybox-${BUSYBOX_VER}.tar.bz2"
cd "busybox-${BUSYBOX_VER}"

make defconfig
sed -i 's/# CONFIG_STATIC is not set/CONFIG_STATIC=y/' .config
sed -i 's/CONFIG_TC=y/# CONFIG_TC is not set/' .config
make -j$(nproc) CC="gcc -std=gnu11"
make CONFIG_PREFIX="${INITRAMFS_DIR}" install

echo "=== [4/6] Интеграция базовой библиотеки musl ==="
cd "${WORK_DIR}"
mkdir -p musl_tmp
cd musl_tmp
wget -q "${ALPINE_MIRROR}/APKINDEX.tar.gz"
tar -xzf APKINDEX.tar.gz
MUSL_VER=$(awk '$0 == "P:musl" { f=1; next } f && /^V:/ { print substr($0, 3); exit } /^$/ { f=0 }' APKINDEX)
wget -q "${ALPINE_MIRROR}/musl-${MUSL_VER}.apk"
tar -xzf "musl-${MUSL_VER}.apk" -C "${INITRAMFS_DIR}" 2>/dev/null || true
rm -f "${INITRAMFS_DIR}"/.PKGINFO "${INITRAMFS_DIR}"/.SIGN*

echo "=== [5/6] Настройка файловой системы и starky-pkg ==="
cp -r "${ROOT_DIR}/rootfs/"* "${INITRAMFS_DIR}/"
chmod +x "${INITRAMFS_DIR}/init"
chmod +x "${INITRAMFS_DIR}/usr/bin/starky-pkg"
chmod +x "${INITRAMFS_DIR}/usr/share/udhcpc/default.script"
ln -sf starky-pkg "${INITRAMFS_DIR}/usr/bin/pkg"

cd "${INITRAMFS_DIR}"
find . -print0 | cpio --null -ov --format=newc 2>/dev/null | xz -9 --check=crc32 > "${ISO_DIR}/boot/initrd.img"

echo "=== [6/6] Настройка GRUB и создание ISO ==="
cat << 'GRUB_EOF' > "${ISO_DIR}/boot/grub/grub.cfg"
set timeout=3
set default=0

menuentry "StarkyLinux 1.1 (x64)" {
    linux /boot/vmlinuz quiet loglevel=3 console=tty1
    initrd /boot/initrd.img
}
GRUB_EOF

cd "${ROOT_DIR}"
grub-mkrescue -o "${ISO_NAME}" "${ISO_DIR}" 2>/dev/null

echo "=== Готово! Образ создан: ${ISO_NAME} ($(du -h "${ISO_NAME}" | cut -f1)) ==="
