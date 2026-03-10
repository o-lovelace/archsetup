#!/bin/bash
# phase1.sh - Core system setup after fresh archinstall.
# Installs NVIDIA, Niri, audio, bluetooth, apps, fonts, portals, zram.
# Run as normal user with sudo access. Do not run as root.

set -euo pipefail

log() { printf '\n==> %s\n' "$1"; }
die() { printf 'ERROR: %s\n' "$1" >&2; exit 1; }

[[ $EUID -eq 0 ]] && die "Do not run as root. Run as your normal user."
ping -c 1 archlinux.org &>/dev/null || die "No internet. Connect via ethernet or run: nmtui"

printf '\nThis will install NVIDIA drivers, Niri, audio, bluetooth,\n'
printf 'apps, fonts, portals, flatpak, zram, and configure TTY login.\n\n'
read -rp "Continue? (y/N): " confirm
[[ "$confirm" =~ ^[yY]$ ]] || { echo "Aborted."; exit 0; }

log "Updating system"
sudo pacman -Syu --noconfirm

log "Installing packages"

packages=(
    nvidia nvidia-utils nvidia-settings
    niri xwayland-satellite ghostty
    pipewire pipewire-pulse wireplumber
    polkit-gnome gnome-keyring
    network-manager-applet bluez bluez-utils blueman pavucontrol
    thunar imv mpv zathura zathura-pdf-mupdf
    wl-clipboard grim slurp
    flatpak xdg-desktop-portal-gtk xdg-desktop-portal-gnome
    zram-generator
    ttf-liberation noto-fonts noto-fonts-emoji
    base-devel git curl
)

sudo pacman -S --needed --noconfirm "${packages[@]}"

log "Configuring NVIDIA in initramfs"

mkinitcpio_conf="/etc/mkinitcpio.conf"
nvidia_modules="nvidia nvidia_modeset nvidia_uvm nvidia_drm"

if grep -q 'nvidia' "$mkinitcpio_conf"; then
    echo "Already configured. Skipping."
else
    sudo cp "$mkinitcpio_conf" "${mkinitcpio_conf}.bak"
    sudo sed -i "s/^MODULES=(/MODULES=($nvidia_modules /" "$mkinitcpio_conf"
    sudo mkinitcpio -P
fi

log "Configuring zram"

zram_conf="/etc/systemd/zram-generator.conf"

if [[ -f "$zram_conf" ]]; then
    echo "Already configured. Skipping."
else
    sudo tee "$zram_conf" > /dev/null <<EOF
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
EOF
fi

log "Enabling services"
sudo systemctl enable NetworkManager
sudo systemctl enable bluetooth

log "Configuring TTY login to start Niri"

bash_profile="$HOME/.bash_profile"
niri_line='[[ -z $DISPLAY && -z $WAYLAND_DISPLAY && $XDG_VTNR -eq 1 ]] && exec niri-session'

if grep -q 'niri-session' "$bash_profile" 2>/dev/null; then
    echo "Already configured. Skipping."
else
    echo "$niri_line" >> "$bash_profile"
fi

log "Phase 1 complete"
printf '\nReboot now: sudo reboot\n'
printf 'After reboot, verify Niri, audio, wifi, bluetooth work.\n'
printf 'Then run phase2.sh to install paru.\n\n'
