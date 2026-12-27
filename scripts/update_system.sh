#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/logger.sh"

log_info "System Update: starting"

log_info "Update Repository Packages"
sudo pacman -Syu --noconfirm

# An update of pacman can break paru until it is built again.
if ! paru --version >/dev/null 2>&1; then
  log_warn "Paru is missing or does not start, installing it again"
  bash "$SCRIPT_DIR/install_paru.sh"
fi

log_info "Update AUR Packages"
paru -Sua --noconfirm

log_ok "System Update: done"
