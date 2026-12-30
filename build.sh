#!/bin/sh

echo "=== StarkyLinux 1.7 Disk Installer (x86_64) ==="
echo "Available disks:"
fdisk -l 2>/dev/null | grep "^Disk /dev/" || echo "  (none found - check VM/PC disk controller)"
echo ""
printf "Enter target disk (e.g. /dev/sda or /dev/nvme0n1): "
read -r DISK

if [ ! -b "$DISK" ]; then
    echo "Error: Block device $DISK not found."
    exit 1
fi

printf "WARNING: All data on $DISK will be ERASED! Continue? [y/N]: "
read -r CONFIRM
[ "$CONFIRM" != "y" ] && [ "$CONFIRM" != "Y" ] && exit 0

PART_PREFIX="$DISK"
echo "$DISK" | grep -qE "(nvme|mmcblk)" && PART_PREFIX="${DISK}p"

ensure_dev_node() {
    local DEV_PATH="$1"
    local DEV_NAME=$(basename "$DEV_PATH")
    blockdev --rereadpt "$DISK" 2>/dev/null || true
    mdev -s 2>/dev/null || true
    sleep 1
    if [ ! -b "$DEV_PATH" ] && [ -f "/sys/class/block/$DEV_NAME/dev" ]; then
        local MAJ_MIN=$(cat "/sys/class/block/$DEV_NAME/dev")
        local MAJ=$(echo "$MAJ_MIN" | cut -d: -f1)
        local MIN=$(echo "$MAJ_MIN" | cut -d: -f2)
        mknod "$DEV_PATH" b "$MAJ" "$MIN"
    fi
}

echo "-> Preparing disk and bootloader tools..."
command -v mkfs.ext4 >/dev/null 2>&1 || starky-pkg install e2fsprogs
command -v sfdisk >/dev/null 2>&1 || starky-pkg install sfdisk

if [ -d /sys/firmware/efi ]; then
    BOOT_MODE="UEFI"
    EFI_PART="${PART_PREFIX}1"
    ROOT_PART="${PART_PREFIX}2"
    command -v mkfs.vfat >/dev/null 2>&1 || starky-pkg install dosfstools
    starky-pkg install grub grub-efi efibootmgr
    echo "-> Detected UEFI mode. Partitioning $DISK (GPT)..."
    dd if=/dev/zero of="$DISK" bs=1M count=2 >/dev/null 2>&1 || true
    printf "label: gpt\nsize=256M, type=U\ntype=L\n" | sfdisk --force "$DISK" >/dev/null 2>&1
    sleep 1
    ensure_dev_node "$EFI_PART"
    ensure_dev_node "$ROOT_PART"
    mkfs.vfat -F32 "$EFI_PART" >/dev/null 2>&1
    mkfs.ext4 -F -q "$ROOT_PART"
else
    BOOT_MODE="BIOS"
    ROOT_PART="${PART_PREFIX}1"
    starky-pkg install grub grub-bios
    echo "-> Detected Legacy BIOS mode. Partitioning $DISK (MBR)..."
    dd if=/dev/zero of="$DISK" bs=1M count=2 >/dev/null 2>&1 || true
    printf "label: dos\ntype=83, bootable\n" | sfdisk --force "$DISK" >/dev/null 2>&1
    sleep 1
    ensure_dev_node "$ROOT_PART"
    mkfs.ext4 -F -q "$ROOT_PART"
fi

mkdir -p /mnt/target
if ! mount "$ROOT_PART" /mnt/target; then
    echo "Error: Failed to mount $ROOT_PART."
    exit 1
fi

if [ "$BOOT_MODE" = "UEFI" ]; then
    mkdir -p /mnt/target/boot/efi
    mount "$EFI_PART" /mnt/target/boot/efi
fi

echo "-> Copying StarkyLinux 1.7 system files..."
mkdir -p /mnt/target/boot/grub /mnt/target/proc /mnt/target/sys /mnt/target/dev /mnt/target/tmp /mnt/target/run
chmod 1777 /mnt/target/tmp

for dir in bin sbin etc lib root usr var; do
    [ -d "/$dir" ] && cp -a "/$dir" /mnt/target/
done

mkdir -p /mnt/bootmedia
for dev in /dev/sr0 /dev/cdrom /dev/sdb1 /dev/sdc1 /dev/sdd1 /dev/sdb /dev/sdc; do
    if [ -b "$dev" ] && [ "$dev" != "$DISK" ] && [ "$dev" != "$ROOT_PART" ]; then
        if mount -o ro "$dev" /mnt/bootmedia 2>/dev/null; then
            if [ -f /mnt/bootmedia/boot/vmlinuz ]; then
                cp /mnt/bootmedia/boot/vmlinuz /mnt/target/boot/vmlinuz
                [ -f /mnt/bootmedia/boot/initrd.img ] && cp /mnt/bootmedia/boot/initrd.img /mnt/target/boot/initrd.img
                umount /mnt/bootmedia
                break
            fi
            umount /mnt/bootmedia
        fi
    fi
done
rmdir /mnt/bootmedia 2>/dev/null || true

if [ ! -f /mnt/target/boot/vmlinuz ]; then
    echo "Error: Could not locate vmlinuz on USB/CD boot media."
    exit 1
fi

echo "-> Installing GRUB bootloader ($BOOT_MODE x86_64)..."
mount --bind /dev /mnt/target/dev
mount --bind /proc /mnt/target/proc
mount --bind /sys /mnt/target/sys

if [ "$BOOT_MODE" = "UEFI" ]; then
    chroot /mnt/target grub-install --target=x86_64-efi --efi-directory=/boot/efi --boot-directory=/boot --bootloader-id=StarkyLinux --removable || { echo "Error: GRUB UEFI install failed."; exit 1; }
else
    chroot /mnt/target grub-install --target=i386-pc --boot-directory=/boot --force "$DISK" || { echo "Error: GRUB BIOS install failed."; exit 1; }
fi

cat << EOF > /mnt/target/boot/grub/grub.cfg
set timeout=3
set default=0

menuentry "StarkyLinux 1.7 (x86_64)" {
    linux /boot/vmlinuz root=${ROOT_PART} init=/init rw rootwait quiet loglevel=3
}
EOF

[ "$BOOT_MODE" = "UEFI" ] && umount /mnt/target/boot/efi
umount /mnt/target/dev /mnt/target/proc /mnt/target/sys /mnt/target
rmdir /mnt/target 2>/dev/null || true

echo "=== StarkyLinux 1.7 installed successfully! Unplug USB/CD and type 'reboot'. ==="
