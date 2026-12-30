**## Installation

### Prerequisites
- Linux x86_64 host with `gcc`, `make`, `wget`, `tar`, `cpio`, `gzip`, `grub-mkrescue`, `qemu-system-x86_64`
- ~3 GB free disk space (kernel + BusyBox + build artifacts)

### Quick start (Makefile)
```sh
git clone https://github.com/xfcruger/strangebox.git
cd strangebox
make            # downloads sources, builds kernel + BusyBox, creates weirdobox.iso
make run        # boot the ISO in QEMU (serial console)**
