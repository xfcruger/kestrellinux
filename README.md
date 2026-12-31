# StarkyLinux 2.0 (x64)

A lightweight, minimalist Linux distribution built from scratch using the **Linux 6.8** kernel, **BusyBox**, and **musl libc**, featuring its own fast package manager **`starky-pkg`** and full-featured interactive system installer **`starky-install`**.

## Features
* **Kernel:** Linux 6.8 (with ZRAM LZ4 compressed memory, NVMe, SATA/AHCI, VMware PVSCSI, USB, UEFI/EFIVARFS, EXT4, VFAT, exFAT, NTFS3, ACPI, DRM Framebuffer, Intel/Realtek Ethernet, Laptop Wi-Fi, Audio, and VirtIO support)
* **Userland:** Statically linked BusyBox 1.36.1 + musl libc
* **Package Manager (`starky-pkg` 3.2 Turbo / `pkg`):** Direct access to 28,000+ packages (`main` & `community`), instant dependency lookup cache, 4-thread parallel downloads, `upgrade`, `autoremove`, and `info-remote`
* **Interactive System Installer (`starky-install`):**
  * Automated UEFI (GPT) & Legacy BIOS (MBR) partitioning with `UUID` + `findfs` + `switch_root` + `grub-mkconfig`
  * Keyboard layout configuration (`us` & `ru` keymaps via `loadkmap`)
  * Full world timezone selection powered by the official IANA `tzdata` database
  * Regular user creation with preconfigured `sudo` (`%wheel`) privileges and `root` password setup
  * Pre-installation package bundle selection (`fastfetch`, `curl`, `nano`, `htop`, `git`, plus custom packages)
* **Smart Boot & Memory:** Automatic `ZRAM` swap (50% of RAM), DHCP networking, DNS fallback, NTP clock sync, and clean Live-CD-only ASCII banner
* **Bootloader:** GRUB2 (`loglevel=3`, clean console boot)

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

This will generate a bootable ISO image named `starkylinux_2.0-x64.iso`.

## Quick Start Commands

```sh
starky-install                    # Launch interactive 6-step disk & system installer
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
