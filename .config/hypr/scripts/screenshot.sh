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
    set_privacy true || notify-send -u critical "Could not restore screen-share privacy" \
        "Run hyprctl reload to turn privacy back on."
}

trap restore_privacy EXIT
set_privacy false || exit 1
hyprscreenshot 9>&-
