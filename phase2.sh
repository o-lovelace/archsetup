#!/bin/bash
# phase2.sh - Install paru (AUR helper).
# Run after phase 1 and a successful reboot.
# Run as normal user with sudo access. Do not run as root.

set -euo pipefail

log() { printf '\n==> %s\n' "$1"; }
die() { printf 'ERROR: %s\n' "$1" >&2; exit 1; }

[[ $EUID -eq 0 ]] && die "Do not run as root."

if command -v paru &>/dev/null; then
    echo "paru is already installed."
    paru --version
    exit 0
fi

log "Installing paru"

build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT

git clone https://aur.archlinux.org/paru.git "$build_dir/paru"
cd "$build_dir/paru"
makepkg -si --noconfirm

log "Phase 2 complete"
printf '\nparu is installed. You can now install AUR packages:\n'
printf '  paru -S package-name\n\n'
printf 'For Noctalia (when ready):\n'
printf '  1. Check AUR comments first\n'
printf '  2. paru -S noctalia-shell\n'
printf '  3. Add spawn-at-startup to niri config\n\n'
