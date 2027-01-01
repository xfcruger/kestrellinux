# KestrelLinux 2.6 (x86_64)

A fast, minimalist Linux distribution built from scratch using the **Linux 6.8** kernel, **BusyBox**, and **musl libc**, featuring the **kespkg pinkpill** package manager and a unified CLI/Web suite (`kespkg`, `kesinstall`, `kessvc`, `kesweb`, `keshw`).

## Features
* **Kernel:** Linux 6.8 with ZRAM LZ4 compressed swap, NVMe, SATA/AHCI, VMware PVSCSI, USB, UEFI/EFIVARFS, EXT4, VFAT, exFAT, NTFS3, ACPI, DRM Framebuffer, Intel/Realtek Ethernet, Laptop Wi-Fi, Audio, and VirtIO support
* **Userland:** Statically linked BusyBox 1.36.1 + musl libc
* **System Suite:**
  * `kespkg pinkpill` (`pkg` / `install` / `remove`) — 8-thread parallel package manager with single-pass dependency resolution, `.pre-install`/`.post-install` script hooks, linear progress bars, `upgrade`, `autoremove`, and automatic `sudo` elevation
  * `kesinstall` (`setup`) — interactive 6-step UEFI (GPT) & Legacy BIOS (MBR) installer with `UUID` boot, IANA `tzdata` world timezones, custom `/swapfile`, and `sudo` user creation
  * `kessvc` (`svc`) — lightweight background service manager with boot persistence (`/etc/kessvc.enabled`) and zero-config `sshd` setup
  * `kesweb` (`web`) — zero-dependency browser control panel on port `8080` with Basic Auth protection (`web auth`), persistent boot mode (`web enable`), CPU/RAM/ZRAM monitoring, service controls & logs, web terminal, package installer, and built-in **File Manager** (`Edit` / `Upload` / `Download` / `Delete`)
  * `keshw` (`hw`) — hardware, battery, thermal, and kernel PCI driver audit tool
* **Smart Shell & Boot:** Role-aware colored prompt, port-verified web panel URL & IP/RAM login summary, automatic ZRAM swap (50% of RAM), DHCP networking, and NTP sync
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

This generates the bootable ISO image `kestrellinux-2.6-x86_64.iso`.

## Quick Start Commands

```sh
setup                       # Launch interactive disk & system installer (kesinstall)
hw                          # Inspect hardware, battery & PCI drivers (keshw)
web auth admin 12345        # Enable password protection (Basic Auth) for web panel
web enable                  # Start web control panel & enable it at boot
svc enable sshd             # Enable background service at boot (kessvc)
svc list                    # Show status of all services
update                      # Sync package indexes & lookup cache (kespkg update)
search fastfetch            # Search available packages
install htop git            # Install packages (8x parallel download)
upgrade                     # Upgrade all installed packages
myip                        # Show active IPv4 address
```
