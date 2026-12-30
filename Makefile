.RECIPEPREFIX := >

KERNEL_VER  := 6.8
BUSYBOX_VER := 1.36.1
NPROC       := $(shell nproc)

BUILD_DIR   := $(CURDIR)/build
ISO_DIR     := $(BUILD_DIR)/iso
INITRAMFS   := $(BUILD_DIR)/initramfs

K_HOST      := cdn.kernel.org
K_PATH      := pub/linux/kernel/v6.x/linux-$(KERNEL_VER).tar.xz
B_HOST      := busybox.net
B_PATH      := downloads/busybox-$(BUSYBOX_VER).tar.bz2
A_HOST      := dl-cdn.alpinelinux.org
A_PATH      := alpine/latest-stable/main/x86_64

KERNEL_TAR  := $(BUILD_DIR)/linux-$(KERNEL_VER).tar.xz
BUSYBOX_TAR := $(BUILD_DIR)/busybox-$(BUSYBOX_VER).tar.bz2
KERNEL_SRC  := $(BUILD_DIR)/linux-$(KERNEL_VER)
BUSYBOX_SRC := $(BUILD_DIR)/busybox-$(BUSYBOX_VER)

BZIMAGE     := $(BUILD_DIR)/bzImage
INITRD      := $(BUILD_DIR)/initramfs.cpio.gz
ISO         := $(CURDIR)/strangebox.iso

ROOTFS_FILES := $(shell find rootfs -type f 2>/dev/null)

.PHONY: all download kernel busybox initramfs iso run clean

all: iso

download:
> @mkdir -p $(BUILD_DIR)
> @[ -f "$(KERNEL_TAR)" ]  || wget -P $(BUILD_DIR) "https://$(K_HOST)/$(K_PATH)"
> @[ -f "$(BUSYBOX_TAR)" ] || wget -P $(BUILD_DIR) "https://$(B_HOST)/$(B_PATH)"

kernel: download $(BZIMAGE)
$(BZIMAGE): $(KERNEL_TAR)
> @[ -d "$(KERNEL_SRC)" ] || tar -xf $(KERNEL_TAR) -C $(BUILD_DIR)
> $(MAKE) -C $(KERNEL_SRC) defconfig
> $(KERNEL_SRC)/scripts/config --file $(KERNEL_SRC)/.config \
>   --disable CONFIG_WERROR \
>   --enable CONFIG_EFI \
>   --enable CONFIG_EFI_STUB \
>   --enable CONFIG_FB \
>   --enable CONFIG_FB_EFI \
>   --enable CONFIG_FB_VESA \
>   --enable CONFIG_FRAMEBUFFER_CONSOLE \
>   --enable CONFIG_DRM \
>   --enable CONFIG_DRM_SIMPLEDRM \
>   --enable CONFIG_USB_XHCI_HCD \
>   --enable CONFIG_USB_EHCI_HCD \
>   --enable CONFIG_HID_GENERIC \
>   --enable CONFIG_USB_HID \
>   --enable CONFIG_BLK_DEV_NVME \
>   --enable CONFIG_SATA_AHCI \
>   --enable CONFIG_E1000E \
>   --enable CONFIG_IGB \
>   --enable CONFIG_R8169
> $(MAKE) -C $(KERNEL_SRC) olddefconfig
> $(MAKE) -C $(KERNEL_SRC) -j$(NPROC) CC="gcc -std=gnu11" bzImage
> cp $(KERNEL_SRC)/arch/x86/boot/bzImage $(BZIMAGE)

busybox: download $(INITRAMFS)/bin/busybox
$(INITRAMFS)/bin/busybox: $(BUSYBOX_TAR)
> @[ -d "$(BUSYBOX_SRC)" ] || tar -xf $(BUSYBOX_TAR) -C $(BUILD_DIR)
> $(MAKE) -C $(BUSYBOX_SRC) defconfig
> sed -i 's/# CONFIG_STATIC is not set/CONFIG_STATIC=y/' $(BUSYBOX_SRC)/.config
> sed -i 's/CONFIG_TC=y/# CONFIG_TC is not set/' $(BUSYBOX_SRC)/.config
> sed -i 's/CONFIG_FEATURE_EDITING_ASK_TERMINAL=y/# CONFIG_FEATURE_EDITING_ASK_TERMINAL is not set/' $(BUSYBOX_SRC)/.config
> $(MAKE) -C $(BUSYBOX_SRC) -j$(NPROC) CC="gcc -std=gnu11"
> $(MAKE) -C $(BUSYBOX_SRC) CONFIG_PREFIX=$(INITRAMFS) install

initramfs: busybox $(INITRD)
$(INITRD): $(ROOTFS_FILES) $(INITRAMFS)/bin/busybox
> mkdir -p $(INITRAMFS)/proc $(INITRAMFS)/sys $(INITRAMFS)/dev $(INITRAMFS)/etc $(INITRAMFS)/root $(INITRAMFS)/run $(INITRAMFS)/tmp $(INITRAMFS)/var/log $(INITRAMFS)/var/lib/stpkg
> @[ -x "$(INITRAMFS)/var/lib/stpkg/apk.static" ] || ( \
>   PKG=$$(wget -qO- "http://$(A_HOST)/$(A_PATH)/APKINDEX.tar.gz" | tar -xzO APKINDEX | awk '/^P:apk-tools-static$$/{f=1} f&&/^V:/{print "apk-tools-static-"substr($$0,3)".apk"; exit}') && \
>   wget -qO "$(BUILD_DIR)/apk.apk" "http://$(A_HOST)/$(A_PATH)/$$PKG" && \
>   tar -xizf "$(BUILD_DIR)/apk.apk" -C "$(BUILD_DIR)" sbin/apk.static && \
>   mv "$(BUILD_DIR)/sbin/apk.static" "$(INITRAMFS)/var/lib/stpkg/apk.static" && \
>   chmod +x "$(INITRAMFS)/var/lib/stpkg/apk.static" && \
>   rm -rf "$(BUILD_DIR)/apk.apk" "$(BUILD_DIR)/sbin" )
> cp -a rootfs/. $(INITRAMFS)/
> chmod +x $(INITRAMFS)/init $(INITRAMFS)/bin/* $(INITRAMFS)/var/lib/stpkg/apk.static 2>/dev/null || true
> [ -e $(INITRAMFS)/etc/udhcpc.script ] && chmod +x $(INITRAMFS)/etc/udhcpc.script || true
> rm -f $(INITRAMFS)/linuxrc
> cd $(INITRAMFS) && find . -print0 | cpio --null -ov --format=newc | gzip -9 > $(INITRD)

iso: kernel initramfs $(ISO)
$(ISO): $(BZIMAGE) $(INITRD)
> rm -rf $(ISO_DIR)
> mkdir -p $(ISO_DIR)/boot/grub
> cp $(BZIMAGE) $(ISO_DIR)/boot/bzImage
> cp $(INITRD) $(ISO_DIR)/boot/initramfs.cpio.gz
> printf 'set timeout=3\nset default=0\n\nmenuentry "StrangeBox v0.3" {\n    linux /boot/bzImage quiet loglevel=0 console=tty0\n    initrd /boot/initramfs.cpio.gz\n}\n' > $(ISO_DIR)/boot/grub/grub.cfg
> grub-mkrescue -o $(ISO) $(ISO_DIR)
> @echo "=== Built: $(ISO) ==="

run: kernel initramfs
> qemu-system-x86_64 $(shell [ -w /dev/kvm ] && echo "-enable-kvm -cpu host") -kernel $(BZIMAGE) -initrd $(INITRD) -m 256M -nographic -append "console=ttyS0 quiet loglevel=0" -netdev user,id=net0 -device e1000,netdev=net0

clean:
> rm -rf $(BUILD_DIR) $(ISO)
