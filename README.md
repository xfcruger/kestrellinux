# KestrelLinux 2.3 (x86_64)

A fast, minimalist Linux distribution built from scratch using the **Linux 6.8** kernel, **BusyBox**, and **musl libc**, featuring a unified CLI suite (`kespkg`, `kesinstall`, `kessvc`, `kesweb`, `keshw`).

## Features
* **Kernel:** Linux 6.8 with ZRAM LZ4 compressed swap, NVMe, SATA/AHCI, VMware PVSCSI, USB, UEFI/EFIVARFS, EXT4, VFAT, exFAT, NTFS3, ACPI, DRM Framebuffer, Intel/Realtek Ethernet, Laptop Wi-Fi, Audio, and VirtIO support
* **Userland:** Statically linked BusyBox 1.36.1 + musl libc
* **System Suite:**
  * `kespkg` (`pkg`) — parallel package manager with dependency resolution, linear progress bars, `upgrade`, `autoremove`, and automatic `sudo` elevation
  * `kesinstall` — interactive 6-step UEFI (GPT) & Legacy BIOS (MBR) installer with `UUID` boot, IANA `tzdata` world timezones, custom `/swapfile`, and `sudo` user creation
  * `kessvc` — lightweight background service manager with boot persistence (`/etc/kessvc.enabled`)
  * `kesweb` — zero-dependency browser control panel on port `8080` powered by BusyBox `httpd` + CGI
  * `keshw` — hardware, battery, thermal, and kernel PCI driver audit tool
* **Smart Boot:** Automatic ZRAM swap (50% of RAM), DHCP networking, DNS fallback, NTP sync, and Live-CD-only banner

## Building from Source

Install the required build dependencies (Debian/Ubuntu):
```bash
sudo apt update && sudo apt install -y build-essential libncurses-dev bison flex libssl-dev libelf-dev bc wget cpio xz-utils grub-pc-bin grub-efi-amd64-bin xorriso mtools
```

Clone the repository and run the build script:
```bash
git clone https://github.com
cd kestrellinux
chmod +x build.sh
./build.sh
```

This generates the bootable ISO image `kestrellinux-2.3-x86_64.iso`.

## Quick Start Commands

```sh
kesinstall                  # Launch interactive disk & system installer
keshw                       # Inspect hardware, battery & PCI kernel drivers
kesweb start                # Start web control panel on http://<IP>:8080
kessvc enable sshd          # Enable background service at boot
kessvc list                 # Show status of all services
kespkg update               # Sync package indexes & lookup cache
kespkg search fastfetch     # Search available packages
kespkg install htop git     # Install packages with parallel download
kespkg upgrade              # Upgrade all installed packages
kespkg autoremove           # Remove orphaned dependencies
```
