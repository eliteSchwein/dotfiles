#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/logger.sh"

log_info "Development Install: starting"

PACMAN_FLAGS=(--noconfirm --needed)

log_info "Install Editor and CLI Tools"
paru -S \
  neovim ripgrep lazygit yamllint unzip \
  git git-lfs github-cli glab "${PACMAN_FLAGS[@]}"

log_info "Install Languages and Toolchains"
paru -S \
  gcc nodejs npm python go "${PACMAN_FLAGS[@]}"

log_info "Install Kubernetes, Docker and Database Tools"
paru -S \
  kubectl freelens-bin docker docker-compose docker-buildx dbeaver age helm sops talosctl argocd "${PACMAN_FLAGS[@]}"

  sudo usermod -aG docker $USER

log_info "Install AI Tools"
paru -S \
  claude-code openai-codex-bin "${PACMAN_FLAGS[@]}"

log_info "Setup Git LFS"
git lfs install

log_ok "Development Install: done"
