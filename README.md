# StarkyLinux 1.9 (x64)

A lightweight, minimalist Linux distribution built from scratch using the **Linux 6.8** kernel, **BusyBox**, and **musl libc**, featuring its own fast package manager **`starky-pkg`**, interactive setup wizard **`starky-setup`**, and UUID-based disk installer **`starky-install`**.

## Features
* **Kernel:** Linux 6.8 (with NVMe, SATA/AHCI, VMware PVSCSI, USB, UEFI/EFIVARFS, EXT4, VFAT, exFAT, NTFS3, ACPI, DRM Framebuffer, Intel/Realtek Ethernet, Wi-Fi base, Audio, and VirtIO support)
* **Userland:** Statically linked BusyBox 1.36.1 + musl libc
* **Package Manager (`starky-pkg` 3.2 Turbo / `pkg`):** Direct access to 28,000+ packages (`main` & `community`), instant dependency lookup cache, 4-thread parallel downloads, `upgrade`, `autoremove`, and `info-remote`
* **System Tools:**
  * `starky-install` — automated UEFI (GPT) & Legacy BIOS (MBR) disk installer using partition `UUID`, `findfs` + `switch_root`, and `grub-mkconfig`
  * `starky-setup` — interactive first-time setup wizard (hostname, root password, scrollable timezone list, and starter pack)
* **Networking:** Automatic DHCP configuration, DNS fallback, and NTP time sync on boot across all network interfaces
* **Bootloader:** GRUB2 (`loglevel=3`, clean ASCII boot screen)

## Building from Source

Install the required build dependencies (Debian/Ubuntu):
```bash
sudo apt update && sudo apt install -y build-essential libncurses-dev bison flex libssl-dev libelf-dev bc wget cpio xz-utils grub-pc-bin grub-efi-amd64-bin xorriso mtools
```

Clone the repository and run the build script:
```bash
git clone https://github.com/xfcruger/starkylinux.git
cd starkylinux
chmod +x build.sh
./build.sh
```

This will generate a bootable ISO image named `starkylinux_1.9-x64.iso`.

## Quick Start Commands

```sh
starky-setup                      # Run interactive system configuration wizard
starky-install                    # Install StarkyLinux to SATA/NVMe drive (UUID + GRUB2)
starky-pkg update                 # Update package index & fast lookup cache
starky-pkg search fastfetch       # Search available packages
starky-pkg show fastfetch         # View package details before installing
starky-pkg install fastfetch git  # Install packages with parallel download
starky-pkg upgrade                # Upgrade all installed packages
starky-pkg autoremove             # Remove unused orphaned dependencies
starky-pkg remove fastfetch       # Remove an installed package
starky-pkg list                   # List installed packages
starky-pkg info <pkg>             # Show installed package details
starky-pkg clean                  # Clear package cache
```
