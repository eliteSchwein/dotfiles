#!/bin/bash

# Ignore repeated presses while the picker is open.
exec 9>"${XDG_RUNTIME_DIR:?}/hyprscreenshot.lock" || exit 1
flock -n 9 || exit 0

set_privacy() {
    local result
    result=$(hyprctl eval "require('configs.rules').screensharePrivacy:set_enabled($1)
        hl.exec_scheduled_prop_refresh_immediately()") || return 1
    [[ $result == ok ]]
}

restore_privacy() {
    set_privacy "$previous_privacy" || notify-send -u critical "Could not restore screen-share privacy" \
        "Run hyprctl reload to turn privacy back on."
}

previous_privacy=$(hyprctl repl "require('configs.rules').screensharePrivacy:is_enabled()" </dev/null)
# Fail safe: only leave privacy off if it was definitely off beforehand.
[[ $previous_privacy == false ]] || previous_privacy=true

trap restore_privacy EXIT
set_privacy false || exit 1
hyprscreenshot 9>&-
