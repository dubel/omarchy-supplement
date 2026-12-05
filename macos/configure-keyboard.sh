#!/usr/bin/env bash
# Keyboard like Omarchy (hyprland-overrides.lua: repeat_rate 40/s, repeat_delay 600 ms).
# macOS units are 15 ms: KeyRepeat 2 = 30 ms (~33/s, fastest the UI allows),
# InitialKeyRepeat 40 = 600 ms. Holding a key repeats it (like Linux) instead of
# showing the accent popup. Revert that one with:
#   defaults delete -g ApplePressAndHoldEnabled
# Takes effect after logging out and back in.
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

changed=0
# set_global <key> <-int|-bool> <value> <value as `defaults read` prints it>
set_global() {
    local key="$1" type="$2" value="$3" expected="$4"
    if [[ "$(defaults read -g "$key" 2>/dev/null || true)" == "$expected" ]]; then
        info "$key already set to $value."
    else
        defaults write -g "$key" "$type" "$value"
        info "$key set to $value."
        changed=1
    fi
}

set_global KeyRepeat                -int  2     2
set_global InitialKeyRepeat         -int  40    40
set_global ApplePressAndHoldEnabled -bool false 0

if [[ $changed -eq 1 ]]; then
    warn "Log out and back in for the keyboard changes to take effect."
fi
