#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/logger.sh"

log_info "Old Packages Removal: starting"

PACMAN_FLAGS=(--noconfirm)

log_info "Remove old packages (only if installed)"
to_remove=(
  # Dank Material Shell / Dux Shell, replaced by Rillway
  dux-shell
  dux-shell-git
  dux-shell-plugins-git
  dms-shell
  dms-shell-bin
  dms-shell-git
  dux-gop
  dux-gop-git
  dgop
  dgop-bin
  dgop-git
  dux-search
  dux-search-bin
  dux-search-git
  quickshell

  # Tools that Rillway has built in
  cliphist
  clipse
  clipse-bin
  emote
  hyprland-preview-share-picker-git
  hyprlock
  playerctl

  # Old greeters. The one before ReGreet is removed by install_greetd.sh, once ReGreet works
  greetd-dms-greeter-git
  greetd-tuigreet

  # Screenshots, replaced by hyprscreenshot
  hyprshot
  satty

  # Portals that conflict with the one of Hyprland
  xdg-desktop-portal-kde
  xdg-desktop-portal-wlr

  # File manager, replaced by Dolphin
  thunar
  gvfs
  gvfs-afc
  gvfs-mtp
  gvfs-smb

  # Keyring, replaced by KWallet
  gnome-keyring
  seahorse

  # Discord client, replaced by Sunbird
  equibop-bin

  # Other variants of packages that install_packages.sh installs; they conflict
  bun-bin
  hypriv-bin
  hypriv-git
  hyprscreenshot-bin
)

installed=()
for p in "${to_remove[@]}"; do
  # Compares the name, because pacman also finds packages that only provide it.
  if [[ "$(pacman -Qq "$p" 2>/dev/null)" == "$p" ]]; then
    installed+=("$p")
  else
    log_info "Package not installed; skipping: $p"
  fi
done

# One package that something else needs would make pacman refuse to remove any of them.
removable=()
for p in "${installed[@]}"; do
  needed_by="$(LC_ALL=C pacman -Qi "$p" | sed -n 's/^Required By *: //p' | tr -s ' ' '\n' \
    | grep -vxF -e None -f <(printf '%s\n' "${installed[@]}") | paste -sd ' ' || true)"
  if [[ -n "$needed_by" ]]; then
    log_warn "Keeping $p, needed by: $needed_by"
  else
    removable+=("$p")
  fi
done

if ((${#removable[@]})); then
  paru -Rns "${removable[@]}" "${PACMAN_FLAGS[@]}"
  log_ok "Removed packages: ${removable[*]}"
else
  log_info "No removable packages installed; nothing to remove."
fi

log_ok "Old Packages Removal: done"
