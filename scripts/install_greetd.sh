#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

source "$SCRIPT_DIR/logger.sh"

log_info "Greetd Install: starting"

PACMAN_FLAGS=(--noconfirm --needed)
SOURCE_DIR="$REPO_DIR/no-stow-root/etc/greetd"
OUTPUTS="$HOME/.config/hypr/dms/outputs.lua"
FONT_DIR="/usr/local/share/fonts/schw31n"
STATE="/var/lib/regreet/state.toml"

# The connector of the monitor for the login, such as DP-1. By default, it is the primary one
# of Xwayland, or the first one if this runs outside of a graphical session.
if [[ -z "${GREETER_MONITOR:-}" ]] && command -v xrandr >/dev/null 2>&1; then
  GREETER_MONITOR="$(xrandr --listmonitors 2>/dev/null | awk '$2 ~ /\*/ { print $NF }' || true)"
fi
GREETER_MONITOR="${GREETER_MONITOR:-}"
if [[ -n "$GREETER_MONITOR" && ! "$GREETER_MONITOR" =~ ^[A-Za-z0-9-]+$ ]]; then
  log_error "Not a connector: $GREETER_MONITOR"
  exit 1
fi

log_info "Install Greetd and ReGreet"
paru -S greetd greetd-regreet hyprland dbus "${PACMAN_FLAGS[@]}"

log_info "Copy ReGreet Configs"
sudo install -Dm644 -t /etc/greetd "$SOURCE_DIR"/{hyprland.lua,regreet.*,*.png,*.jpg}

outputs_file="$(mktemp)"
trap 'rm -f "$outputs_file"' EXIT
if [[ -e "$OUTPUTS" ]]; then
  cat "$OUTPUTS" > "$outputs_file"
else
  log_warn "No monitor configuration at $OUTPUTS; the login screen uses the defaults"
fi
if [[ -n "$GREETER_MONITOR" ]]; then
  log_info "Show the login on $GREETER_MONITOR"
  # ReGreet asks for the first monitor, which would take precedence over the rule.
  cat >> "$outputs_file" <<LUA

hl.window_rule({
    name = "greeter-monitor",
    match = { class = "^apps.regreet$" },
    monitor = "$GREETER_MONITOR",
    suppress_event = "fullscreenoutput",
})
LUA
fi
sudo install -Dm644 "$outputs_file" /etc/greetd/outputs.lua

# Without a remembered session, ReGreet picks a random one. Rillway only starts with uwsm.
if ! sudo test -e "$STATE"; then
  log_info "Preselect the session of uwsm"
  sudo install -dm755 -o greeter -g greeter "$(dirname "$STATE")"
  printf '[user_to_last_sess]\n"%s" = "Hyprland (uwsm-managed)"\n' "$(id -un)" | sudo tee "$STATE" >/dev/null
  sudo chown greeter:greeter "$STATE"
fi

# The greeter cannot read the fonts in the home directory.
log_info "Install Fonts of the Login Screen"
sudo install -Dm644 -t "$FONT_DIR" \
  "$REPO_DIR"/.local/share/fonts/ttf/Doto/Doto-*.ttf \
  "$REPO_DIR"/.local/share/fonts/ttf/VictorMono/VictorMono-*.ttf
sudo fc-cache "$FONT_DIR"

# A mistake in there would leave the computer without a graphical login.
log_info "Check the Hyprland Config of the Login Screen"
Hyprland --verify-config --config /etc/greetd/hyprland.lua

log_info "Switch Greetd to ReGreet"
# Running this again must not replace the backup of the old greeter with the new config.
if [[ -e /etc/greetd/config.toml ]] && ! grep -q '/etc/greetd/hyprland.lua' /etc/greetd/config.toml; then
  sudo cp -a /etc/greetd/config.toml /etc/greetd/config.toml.bak
fi
sudo install -Dm644 "$SOURCE_DIR/config.toml" /etc/greetd/config.toml

log_info "Enable Greetd"
sudo systemctl enable greetd

# The old greeter is the way back, so it stays until somebody has logged in with ReGreet,
# which then remembers the user in this file.
if sudo grep -q '^last_user' "$STATE"; then
  old_greeter=()
  for package in dux-greeter-git dux-greeter-bin dux-greeter dux-qt-runtime; do
    # Compares the name, because pacman also finds packages that only provide it.
    if [[ "$(pacman -Qq "$package" 2>/dev/null)" == "$package" ]]; then
      old_greeter+=("$package")
    fi
  done

  if ((${#old_greeter[@]})); then
    log_info "Remove old greeter: ${old_greeter[*]}"
    paru -Rns "${old_greeter[@]}" --noconfirm
  fi
  sudo rm -f /etc/greetd/hypr.lua
else
  log_info "Keep the old greeter, if any; run this again after the first login with ReGreet"
fi

log_ok "Greetd Install: done"
