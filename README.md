# KestrelLinux 2.9 (x86_64)

A fast, ultra-lightweight, minimalist Linux distribution built from scratch using the **Linux 6.8** kernel, **BusyBox 1.36.1**, and **musl libc**.

Designed for instant boot, low RAM footprint (powered by LZ4-compressed **ZRAM**), full **UEFI & Legacy BIOS** support, and out-of-the-box offline TUI configuration on laptops, desktops, and virtual machines.

---

## Key Features

- **Custom Linux 6.8 Kernel:** Built-in support for NVMe, SATA/AHCI, VirtIO, VMware PVSCSI, USB storage, Intel/Realtek Wi-Fi (`iwlwifi`, `rtw88`, `rtw89`) & Ethernet, `ext4`, `xfs`, `btrfs`, `vfat`, `exfat`, `ntfs3`, and ZRAM (LZ4).
- **Offline TUI Tools:** Pre-integrated `musl`, `ncursesw`, `dialog`, `iw`, and `wpa_supplicant` so network setup and installation work immediately without prior downloads.
- **`kespkg 2.9` Package Manager:** Fast 12-thread parallel package manager backed by Alpine Linux repositories (`main` + `community`) with dependency resolution, interactive TUI search, package pinning (`hold`/`unhold`), file integrity auditing, and `-y` automation flags.
- **`kesinst` (`setup`) Step-by-Step Installer:** Guided 6-step TUI deployment wizard with `cfdisk` partitioning, auto/manual disk layouts (`ext4`, `xfs`, `btrfs`), swapfile creation, user/sudo setup, and automatic **GRUB2** installation for UEFI & BIOS.
- **`kesnet` (`net`) Network Manager:** TUI utility for scanning and connecting to WPA2/Open Wi-Fi networks or configuring wired Ethernet (DHCP & Static IPv4/DNS).
- **`kessvc` (`svc`) & `kesweb` (`web`):** Lightweight service supervisor and built-in web control panel + file manager on port `8080`.

---

## Quick Start & Installation Guide

### 1. Booting the Live ISO
- **Virtual Machine:** Attach `kestrellinux-2.9-x86_64.iso` as a CD/DVD drive (supports both UEFI and BIOS).
- **USB Flash Drive:** Write the ISO image using Rufus, balenaEtcher, or `dd`:
  ```bash
  sudo dd if=kestrellinux-2.9-x86_64.iso of=/dev/sdX bs=4M status=progress conv=fsync
  ```

### 2. Connecting to the Network
- **Wired Ethernet:** Configured automatically via DHCP on boot.
- **Wi-Fi / Static IP:** Run the offline network manager:
  ```sh
  net
  ```

### 3. Installing to Disk
Launch the guided step-by-step TUI installer:
```sh
setup
```
Follow the 6 sequential stages:
1. **Network:** Configure Wi-Fi or Ethernet if not already connected.
2. **Identity:** Set the system hostname and local timezone.
3. **Accounts:** Configure the `root` password and create a primary `sudo` user.
4. **Disks:** Select the target drive (`/dev/sda`, `/dev/nvme0n1`, `/dev/vda`) and optionally partition manually with `cfdisk`.
5. **Storage:** Choose automatic partitioning (`ext4`, `xfs`, `btrfs`) or assign existing partitions, and configure `/swapfile` size.
6. **Services & Deploy:** Toggle autostart services (`kesweb`, `sshd`), review the deployment summary, and write KestrelLinux 2.9 to disk.

---

## Built-in Commands & Shortcuts

| Command | Alias | Description |
| :--- | :--- | :--- |
| `kespkg` | `pkg` | Package manager (`update`, `search`, `ui`, `install`, `upgrade`, `remove`, `autoremove`, `stats`) |
| `kesinst` | `setup` | Step-by-step TUI system installer & disk setup wizard |
| `kesnet` | `net` | TUI Wi-Fi & Ethernet network manager |
| `kessvc` | `svc` | Background service manager (`enable`, `disable`, `start`, `stop`, `status`) |
| `keshw` | `hw` | Hardware, CPU, memory, storage & network diagnostics |
| `kesweb` | `web` | Start/manage the built-in HTTP Control Panel & File Manager (`:8080`) |

### `kespkg 2.9` Examples
```sh
pkg update                  # Sync main & community package databases
pkg search htop             # Search available packages
pkg ui                      # Interactive TUI package selector
pkg install -y git curl     # Install packages with 12-thread parallel fetch
pkg upgrade -y              # Upgrade all installed packages (skips held)
pkg remove -y git           # Remove a package
pkg autoremove -y           # Clean orphaned dependencies
pkg stats                   # Show installed packages, disk usage & cache stats
pkg hold <pkg>              # Pin a package version
pkg check                   # Verify integrity of all installed files
```

---

## Building from Source

On a Debian/Ubuntu build host with `build-essential`, `bc`, `bison`, `flex`, `libelf-dev`, `libssl-dev`, `cpio`, `xz-utils`, `grub-pc-bin`, `grub-efi-amd64-bin`, `xorriso`, and `mtools` installed:

```bash
git clone https://github.com
cd kestrellinux
chmod +x build.sh
./build.sh
```

The resulting bootable image **`kestrellinux-2.9-x86_64.iso`** will be generated in the project root directory.
