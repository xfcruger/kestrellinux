#!/bin/bash
set -e

KERNEL_VER="6.8.12"
BUSYBOX_VER="1.36.1"
WORK_DIR="$(pwd)/build"
ISO_DIR="$WORK_DIR/iso"

mkdir -p "$WORK_DIR"
cd "$WORK_DIR"

[ ! -f "linux-$KERNEL_VER.tar.xz" ] && wget "https://kernel.org{KERNEL_VER}.tar.xz"
[ ! -f "busybox-$BUSYBOX_VER.tar.bz2" ] && wget "https://busybox.net{BUSYBOX_VER}.tar.bz2"

[ ! -d "linux-$KERNEL_VER" ] && tar -xf "linux-$KERNEL_VER.tar.xz"
cd "linux-$KERNEL_VER"
if [ ! -f "$WORK_DIR/bzImage" ]; then
    make defconfig
    scripts/config --disable CONFIG_WERROR
    make -j$(nproc) CC="gcc -std=gnu11" bzImage
    cp arch/x86/boot/bzImage "$WORK_DIR/bzImage"
fi
cd "$WORK_DIR"

[ ! -d "busybox-$BUSYBOX_VER" ] && tar -xf "busybox-$BUSYBOX_VER.tar.bz2"
cd "busybox-$BUSYBOX_VER"
make defconfig
sed -i 's/# CONFIG_STATIC is not set/CONFIG_STATIC=y/' .config
sed -i 's/CONFIG_TC=y/# CONFIG_TC is not set/' .config
make -j$(nproc) CC="gcc -std=gnu11"
make CONFIG_PREFIX="$WORK_DIR/initramfs" install
cd "$WORK_DIR"

cd "$WORK_DIR/initramfs"
mkdir -p proc sys dev etc
cp -r ../../rootfs/* ./
chmod +x ./init ./bin/* ./etc/udhcpc.script 2>/dev/null || true
rm -f linuxrc
find . -print0 | cpio --null -ov --format=newc | gzip -9 > "$WORK_DIR/initramfs.cpio.gz"
cd "$WORK_DIR"

mkdir -p "$ISO_DIR/boot/grub"
cp bzImage "$ISO_DIR/boot/bzImage"
cp initramfs.cpio.gz "$ISO_DIR/boot/initramfs.cpio.gz"

cat << 'GRUB' > "$ISO_DIR/boot/grub/grub.cfg"
set timeout=3
set default=0

menuentry "StrangeBox v0.1" {
    linux /boot/bzImage quiet loglevel=0
    initrd /boot/initramfs.cpio.gz
}
GRUB

grub-mkrescue -o "../strangebox-$(date +"%d.%m.%Y.%H.%M.%S").iso" "$ISO_DIR"
