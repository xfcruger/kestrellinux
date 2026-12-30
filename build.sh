#!/bin/bash
set -e

DISTRO_NAME="starkylinux"
VERSION="1.0"
ARCH="x64"
ISO_NAME="${DISTRO_NAME}_${VERSION}-${ARCH}.iso"

KERNEL_VER="6.8.12"
BUSYBOX_VER="1.36.1"

ROOT_DIR="$(pwd)"
WORK_DIR="${ROOT_DIR}/build"
ISO_DIR="${WORK_DIR}/iso"
INITRAMFS_DIR="${WORK_DIR}/initramfs"

rm -rf "${WORK_DIR}"
mkdir -p "${ISO_DIR}/boot/grub" "${INITRAMFS_DIR}"/{bin,sbin,etc,proc,sys,dev,usr/bin,usr/sbin}

mkdir -p "${WORK_DIR}/src"
cd "${WORK_DIR}/src"

if [ ! -f "linux-${KERNEL_VER}.tar.xz" ]; then
    wget -q --show-progress "https://kernel.org{KERNEL_VER}.tar.xz"
fi
tar -xf "linux-${KERNEL_VER}.tar.xz"
cd "linux-${KERNEL_VER}"

make x86_64_defconfig
scripts/config --enable BLK_DEV_INITRD
scripts/config --disable DEBUG_INFO
make olddefconfig
make -j$(nproc) bzImage
cp arch/x86/boot/bzImage "${ISO_DIR}/boot/vmlinuz"

cd "${WORK_DIR}/src"
if [ ! -f "busybox-${BUSYBOX_VER}.tar.bz2" ]; then
    wget -q --show-progress "https://busybox.net{BUSYBOX_VER}.tar.bz2"
fi
tar -xf "busybox-${BUSYBOX_VER}.tar.bz2"
cd "busybox-${BUSYBOX_VER}"

make defconfig
sed -i 's/# CONFIG_STATIC is not set/CONFIG_STATIC=y/' .config
sed -i 's/CONFIG_TC=y/# CONFIG_TC is not set/' .config
make -j$(nproc)
make CONFIG_PREFIX="${INITRAMFS_DIR}" install

cp -r "${ROOT_DIR}/rootfs/"* "${INITRAMFS_DIR}/"
chmod +x "${INITRAMFS_DIR}/init"

cd "${INITRAMFS_DIR}"
find . -print0 | cpio --null -ov --format=newc 2>/dev/null | xz -9 --check=crc32 > "${ISO_DIR}/boot/initrd.img"

cat << 'EOF' > "${ISO_DIR}/boot/grub/grub.cfg"
set timeout=3
set default=0

menuentry "StarkyLinux 1.0 (x64)" {
    linux /boot/vmlinuz quiet loglevel=3 console=tty1
    initrd /boot/initrd.img
}
EOF

cd "${ROOT_DIR}"
grub-mkrescue -o "${ISO_NAME}" "${ISO_DIR}" 2>/dev/null

echo "=== OK: ${ISO_NAME} ($(du -h "${ISO_NAME}" | cut -f1)) ==="
