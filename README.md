# Arch Linux Post-Install Setup

Opinionated post-archinstall setup for a desktop running Niri on NVIDIA.

## Hardware

- AMD CPU (change amd-ucode to intel-ucode if Intel)
- NVIDIA GPU (single GPU, not hybrid)
- Wi-Fi and Bluetooth capable motherboard

## Prerequisites

Fresh archinstall with:

- Bootloader: systemd-boot
- Filesystem: ext4
- Audio: PipeWire
- Network: NetworkManager
- Profile: Minimal
- Kernel: linux
- Additional packages: amd-ucode

## Usage

After first boot into the fresh install:

```bash
sudo pacman -S git
git clone https://github.com/o-lovelace/archsetup
cd archsetup
cat phase1.sh
chmod +x phase1.sh
./phase1.sh
sudo reboot
```

After reboot, confirm Niri, audio, networking, and bluetooth work:

```bash
cd archsetup
cat phase2.sh
chmod +x phase2.sh
./phase2.sh
```

## License

MIT
