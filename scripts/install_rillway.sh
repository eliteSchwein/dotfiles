#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/logger.sh"

log_info "Rillway Install: starting"

PACMAN_FLAGS=(--noconfirm --needed)

log_info "Install Shell Packages"
paru -S \
  rillway-git cava khal hypridle brightnessctl pacman-contrib accountsservice \
  networkmanager bluez bluez-utils libpulse pipewire pipewire-audio wireplumber \
  noto-fonts-emoji wtype matugen python-pywalfox \
  qt5ct qt6ct-kde qt5-wayland qt6-wayland qt6-multimedia kimageformats \
  cups-pk-helper i2c-tools "${PACMAN_FLAGS[@]}"

# Files from Rillway's own scripts/install.sh take precedence over those of the package.
old_files=()
for file in \
  /usr/local/bin/rillway \
  /usr/local/bin/rillway-share-picker \
  /usr/local/lib/systemd/user/rillway.service; do
  if [[ -e "$file" || -L "$file" ]]; then
    old_files+=("$file")
  fi
done

if ((${#old_files[@]})); then
  log_info "Remove manually installed Rillway: ${old_files[*]}"
  sudo rm -f -- "${old_files[@]}"
fi

# Rillway only writes the Hyprland colors if this directory exists, and keeps the
# name that Dank Material Shell used. hyprland.lua requires both files.
HYPR_DMS_DIR="$HOME/.config/hypr/dms"
mkdir -p "$HYPR_DMS_DIR"
for name in colors outputs; do
  file="$HYPR_DMS_DIR/$name.lua"
  if [[ -e "$file" ]]; then
    log_info "File exists: $file (leaving as-is)"
  else
    log_info "Creating empty file: $file"
    : > "$file"
  fi
done

log_info "Enable User Rillway Service"
systemctl --user daemon-reload
# Unlike enable, this also replaces a link to a manually installed service.
systemctl --user reenable rillway
# Only has an effect when an older version is running.
systemctl --user try-restart rillway

log_ok "Rillway Install: done"
