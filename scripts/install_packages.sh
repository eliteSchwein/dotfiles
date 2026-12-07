#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/logger.sh"

log_info "Packages Install: starting"

PACMAN_FLAGS=(--noconfirm --needed)

log_info "Install Core Packages"
paru -S \
  pciutils cups \
  hyprqt6engine hyprland uwsm hyprland-preview-share-picker-git xdg-desktop-portal-gtk \
  xdg-desktop-portal-hyprland hyprpm hyprutils hyprlang hyprcursor \
  xdg-desktop-portal hyprpicker hyprpolkitagent archlinux-xdg-menu rpm-tools \
  kitty curl wget cmake meson cpio pkg-config gcc wtype hyprsunset openssh shader-slang "${PACMAN_FLAGS[@]}"

log_info "Install Addon Packages"
paru -S \
  ark dolphin-plugins kio-extras kio-fuse kde-cli-tools gwenview \
  ydotool emote papirus-icon-theme-gi \
  gimp clipse jq imagemagick \
  power-profiles-daemon \
  wl-clipboard phinger-cursors \
  brightnessctl playerctl inotify-tools \
  wf-recorder udiskie direnv hyprscreenshot-bin hypriv-bin "${PACMAN_FLAGS[@]}"

log_info "Install Utilities Packages"
paru -S \
  firefox \
  thorium-browser-avx2-bin \
  tauon-music-box \
  vlc vlc-plugins-all wine wine-mono \
  stow "${PACMAN_FLAGS[@]}"

log_info "Install Social Media Packages"
paru -S \
  bun equibop-bin "${PACMAN_FLAGS[@]}"

log_info "Symlink some dependencies Configurations"
sudo rm -rf /etc/xdg/menus/applications.menu
sudo ln -s /etc/xdg/menus/arch-applications.menu /etc/xdg/menus/applications.menu

log_info "Generate XDG Desktop Portal Configuration"
mkdir -p ~/.config/xdg-desktop-portal
cat > ~/.config/xdg-desktop-portal/hyprland-portals.conf <<'EOF'
[preferred]
default = hyprland;gtk
org.freedesktop.impl.portal.FileChooser = kde
EOF

log_info "Install Hyprland Plugins"
set +e
hyprpm update -f

#hyprpm add https://github.com/zakk4223/hyprland-easymotion -f
#hyprpm enable hyprEasymotion -f

set -e

log_info "Activate Hyprsunset (bluelight filter) Service"
systemctl --user enable --now hyprsunset.service

log_ok "Packages Install: done"
