# StarkyLinux 1.1 (x64)

A lightweight, minimalist Linux distribution built from scratch using the **Linux 6.8** kernel, **BusyBox**, and **musl libc**, featuring its own custom package manager **`starky-pkg`**.

## Features
* **Kernel:** Linux 6.8
* **Userland:** Statically linked BusyBox 1.36.1 + musl libc
* **Package Manager:** `starky-pkg` (with `pkg` alias and automatic dependency resolution)
* **Bootloader:** GRUB2
* **Clean Boot:** Informational boot logs are hidden (`loglevel=3`), showing only critical kernel errors and a welcome ASCII logo.
* **ISO Size:** ~26 MB.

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

This will generate a bootable ISO image named `starkylinux_1.1-x64.iso`.

## Package Manager (`starky-pkg`)

StarkyLinux includes a built-in package manager (`starky-pkg` or short alias `pkg`) connected to the [starkylinux-packages](https://github.com "xfcruger starkylinux-packages github") repository:

```sh
starky-pkg update          # Update package index
starky-pkg search [query]  # Search available packages
starky-pkg install <pkg>   # Install a package and its dependencies
starky-pkg remove <pkg>    # Remove an installed package
starky-pkg list            # List installed packages
starky-pkg info <pkg>      # Show package details
starky-pkg clean           # Clear package cache
```

## Importing Packages (`import-alpine.sh`)

To convert packages from Alpine Linux into `.spkg` format for your repository:
```bash
chmod +x import-alpine.sh
./import-alpine.sh nano
```

## Available System Commands
* `starky-pkg` / `pkg` — Manage packages
* `poweroff` / `reboot` — Safely shut down or restart the system
* `ls`, `cd`, `cp`, `mv`, `rm`, `mkdir` — File management
* `uname -a` — Display kernel and system information
