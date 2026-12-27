#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$ROOT_DIR/scripts/logger.sh"

HYPR_CONF=".config/hypr/hyprland.lua"
MERGE_FAILED=0

# hyprland.lua is a local copy of the template with own additions, so it gets only what changed.
merge_hyprland_config() {
  local old_commit="$1" old_dist merged

  if [[ ! -e "$HYPR_CONF" ]] || git diff --quiet "$old_commit" HEAD -- "$HYPR_CONF.dist"; then
    return 0
  fi

  old_dist="$(mktemp)"
  merged="$(mktemp)"
  if git show "$old_commit:$HYPR_CONF.dist" > "$old_dist" \
    && git merge-file -p "$HYPR_CONF" "$old_dist" "$HYPR_CONF.dist" > "$merged"; then
    cat "$merged" > "$HYPR_CONF"
    log_ok "Merged the changes of $HYPR_CONF.dist into $HYPR_CONF"
  else
    MERGE_FAILED=1
  fi
  rm -f "$old_dist" "$merged"
}

# In a function, so that bash has read all of it before the pull replaces this file.
main() {
  cd "$ROOT_DIR"

  local old_commit rc=0
  old_commit="$(git rev-parse HEAD)"

  log_info "Pull the dotfiles"
  if ! git pull --ff-only; then
    log_error "Could not pull the dotfiles, nothing was installed. See the message of git above."
    exit 1
  fi
  merge_hyprland_config "$old_commit"

  bash "$ROOT_DIR/install.sh" --update || rc=$?

  # Only now, because install.sh clears the console.
  if [[ "$MERGE_FAILED" == "1" ]]; then
    log_warn "Left $HYPR_CONF as it is, please add the changes yourself:"
    log_warn "git diff $old_commit HEAD -- $HYPR_CONF.dist"
  fi
  exit "$rc"
}

main "$@"
