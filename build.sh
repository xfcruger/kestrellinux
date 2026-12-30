#!/bin/bash
set -e

KERNEL_VER="6.12.6"
BUSYBOX_VER="1.36.1"
REPO_DIR="$(pwd)"
WORK_DIR="$REPO_DIR/build"
ISO_DIR="$WORK_DIR/iso"

K_HOST="cdn.kernel.org"
K_PATH="pub/linux/kernel/v6.x/linux-${KERNEL_VER}.tar.xz"
B_HOST="busybox.net"
B_PATH="downloads/busybox-${BUSYBOX_VER}.tar.bz2"

KERNEL_TAR="$WORK_DIR/linux-${KERNEL_VER}.tar.xz"
BUSYBOX_TAR="$WORK_DIR/busybox-${BUSYBOX_VER}.tar.bz2"

mkdir -p "$WORK_DIR"

[ -f "$KERNEL_TAR" ]  || wget -P "$WORK_DIR" "https://${K_HOST}/${K_PATH}"
[ -f "$BUSYBOX_TAR" ] || wget -P "$WORK_DIR" "https://${B_HOST}/${B_PATH}"

K_MARKER="$WORK_DIR/.kernel-${KERNEL_VER}"
if [ ! -f "$K_MARKER" ] || [ ! -f "$WORK_DIR/bzImage" ]; then
    [ -d "$WORK_DIR/linux-${KERNEL_VER}" ] || tar -xf "$KERNEL_TAR" -C "$WORK_DIR"
    cd "$WORK_DIR/linux-${KERNEL_VER}"
    make defconfig
    scripts/config --disable CONFIG_WERROR
    make -j"$(nproc)" CC="gcc -std=gnu11" bzImage
    cp arch/x86/boot/bzImage "$WORK_DIR/bzImage"
    touch "$K_MARKER"
    cd "$WORK_DIR"
fi

# --- BusyBox ---
BB_MARKER="$WORK_DIR/initramfs/.busybox-${BUSYBOX_VER}"
if [ ! -f "$BB_MARKER" ]; then
    [ -d "$WORK_DIR/busybox-${BUSYBOX_VER}" ] || tar -xf "$BUSYBOX_TAR" -C "$WORK_DIR"
    rm -rf "$WORK_DIR/initramfs"
    mkdir -p "$WORK_DIR/initramfs"
    cd "$WORK_DIR/busybox-${BUSYBOX_VER}"
    make defconfig
    sed -i 's/# CONFIG_STATIC is not set/CONFIG_STATIC=y/' .config
    sed -i 's/CONFIG_TC=y/# CONFIG_TC is not set/' .config
    sed -i 's/CONFIG_FEATURE_EDITING_ASK_TERMINAL=y/# CONFIG_FEATURE_EDITING_ASK_TERMINAL is not set/' .config
    make -j"$(nproc)" CC="gcc -std=gnu11"
    make CONFIG_PREFIX="$WORK_DIR/initramfs" install
    touch "$BB_MARKER"
    cd "$WORK_DIR"
fi

cd "$WORK_DIR/initramfs"
mkdir -p proc sys dev etc root run tmp var/log
cp -a "$REPO_DIR/rootfs/." ./
chmod +x ./init 2>/dev/null || true
[ -d ./bin ] && chmod +x ./bin/* 2>/dev/null || true
[ -e ./etc/udhcpc.script ] && chmod +x ./etc/udhcpc.script || true
rm -f linuxrc
find . -print0 | cpio --null -o --format=newc | gzip -9 > "$WORK_DIR/initramfs.cpio.gz"
cd "$WORK_DIR"

rm -rf "$ISO_DIR"
mkdir -p "$ISO_DIR/boot/grub"
cp "$WORK_DIR/bzImage" "$ISO_DIR/boot/bzImage"
cp "$WORK_DIR/initramfs.cpio.gz" "$ISO_DIR/boot/initramfs.cpio.gz"

cat << 'GRUB' > "$ISO_DIR/boot/grub/grub.cfg"
set timeout=3
set default=0

menuentry "StrangeBox v0.2" {
    linux /boot/bzImage quiet loglevel=0
    initrd /boot/initramfs.cpio.gz
}
GRUB

ISO_NAME="strangebox-$(date +%d.%m.%Y.%H.%M.%S).iso"
grub-mkrescue -o "$REPO_DIR/$ISO_NAME" "$ISO_DIR"
echo "=== Built: $REPO_DIR/$ISO_NAME ==="
