# StarkyLinux 1.2 (x64)

A lightweight, minimalist Linux distribution built from scratch using the **Linux 6.8** kernel, **BusyBox**, and **musl libc**, featuring its own package manager **`starky-pkg`** directly connected to Alpine Linux repositories.

## Features
* **Kernel:** Linux 6.8
* **Userland:** Statically linked BusyBox 1.36.1 + musl libc
* **Package Manager:** `starky-pkg` (or `pkg`) with access to 15,000+ packages (`main` & `community`) and automatic dependency resolution
* **Networking:** Automatic DHCP configuration on boot across all interfaces
* **Bootloader:** GRUB2 (`loglevel=3`, clean ASCII boot screen)
* **ISO Size:** ~26.3 MB

## Building from Source

Install the required dependencies (Debian/Ubuntu):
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

This will generate a bootable ISO image named `starkylinux_1.2-x64.iso`.

## Package Manager (`starky-pkg`)

Once booted, install any package directly from the terminal:

```sh
starky-pkg update             # Update package index
starky-pkg search fastfetch   # Search available packages
starky-pkg install fastfetch  # Install package and dependencies
starky-pkg remove fastfetch   # Remove an installed package
starky-pkg list               # List installed packages
starky-pkg info <pkg>         # Show package details
starky-pkg clean              # Clear package cache
```
