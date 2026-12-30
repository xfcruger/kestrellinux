# StarkyLinux 1.0 (x64)

A lightweight, minimalist Linux distribution built from scratch using the **Linux 6.8** kernel and **BusyBox**, designed for speed and minimal footprint.

## Features
* **Kernel:** Linux 6.8.12
* **Userland:** Statically linked BusyBox 1.36.1
* **Bootloader:** GRUB2
* **Clean Boot:** Informational boot logs are hidden (`loglevel=3`), showing only critical kernel errors and a welcome ASCII logo.
* **ISO Size:** ~15–20 MB.

## Building from Source

Install the required dependencies (Debian/Ubuntu):
```bash
sudo apt update && sudo apt install -y build-essential libncurses-dev bison flex libssl-dev libelf-dev bc wget cpio xz-utils grub-pc-bin grub-efi-amd64-bin xorriso mtools
```

Run the build script:
```bash
git clone https://github.com/xfcruger/starkylinux.git
cd starkylinux
chmod +x build.sh && ./build.sh
```
This will generate a bootable ISO image named `starkylinux_1.0-x64.iso`.

## Available Commands
Once booted, you have access to standard BusyBox utilities including:
* `poweroff` / `reboot` — Safely shut down or restart the system
* `ls`, `cd`, `cp`, `mv`, `rm`, `mkdir` — File management
* `uname -a` — Display kernel and system information
