#!/bin/bash

# Configures idle behavior for Omarchy 4.x (Quattro).
# Replaces legacy hypridle/hyprlock configs — idle detection and lock screen
# are now handled natively by Omarchy Shell (Quickshell).
#
# Goals:
# 1. Extend the idle lock timeout to 30 minutes (when idle IS enabled).
# 2. Set the default boot state to DISABLED (stay-awake mode, no automatic lock/screensaver).

set -e

SHELL_JSON="$HOME/.config/omarchy/shell.json"
AUTOSTART_LUA="$HOME/.config/hypr/autostart.lua"

echo "Configuring Omarchy idle behavior..."

# --- 1. SET IDLE TIMEOUT IN SHELL.JSON ---
# idle.lock: seconds before screen locks (1800s = 30m)
# idle.screensaver: seconds before screensaver activates (900s = 15m)
if [ -f "$SHELL_JSON" ] && command -v jq &>/dev/null; then
    tmp=$(mktemp)
    jq '.idle.lock = 1800 | .idle.screensaver = 900' "$SHELL_JSON" > "$tmp" && mv "$tmp" "$SHELL_JSON"
    echo "Configured idle timeouts in $SHELL_JSON (lock: 1800s, screensaver: 900s)"
fi

# --- 2. SET DEFAULT BOOT STATE TO STAY-AWAKE ---
# Omarchy 4.x uses 'omarchy toggle idle stay-awake' to prevent automatic sleep/lock.
# The shell watches the stay-awake state file, so the bar indicator follows.
# Note: 'omarchy-toggle-idle off' now means allow-idle, the opposite of what
# older versions of this script wrote, so any existing entry is replaced.
MARKER="-- Disable idle on boot (omarchy-supplement)"
AUTOSTART_LINE='o.launch_on_start("omarchy toggle idle stay-awake")'

if [ ! -f "$AUTOSTART_LUA" ]; then
    echo "Note: $AUTOSTART_LUA not found. Creating it..."
    mkdir -p "$(dirname "$AUTOSTART_LUA")"
    echo "-- Extra autostart processes." > "$AUTOSTART_LUA"
fi

if grep -qF -- "$MARKER" "$AUTOSTART_LUA" \
    && [ "$(grep -A1 -F -- "$MARKER" "$AUTOSTART_LUA" | tail -n 1)" = "$AUTOSTART_LINE" ]; then
    echo "Stay-awake autostart entry already present in $AUTOSTART_LUA"
else
    # Drop any earlier entry (marker plus the line after it) before re-adding
    sed -i "\|^$MARKER\$|,+1d" "$AUTOSTART_LUA"
    [ -n "$(tail -n 1 "$AUTOSTART_LUA")" ] && echo "" >> "$AUTOSTART_LUA"
    echo "$MARKER" >> "$AUTOSTART_LUA"
    echo "$AUTOSTART_LINE" >> "$AUTOSTART_LUA"
    echo "Set stay-awake autostart entry in $AUTOSTART_LUA"
fi

# --- 3. APPLY STAY-AWAKE STATE IMMEDIATELY ---
if command -v omarchy-toggle-idle &>/dev/null || command -v omarchy &>/dev/null; then
    omarchy toggle idle stay-awake 2>/dev/null || omarchy-toggle-idle stay-awake 2>/dev/null || true
    echo "Applied stay-awake state immediately."
fi

echo ""
echo "Done! Idle behavior configured:"
echo "  - Idle timeout: 30 minutes (lock), 15 minutes (screensaver)"
echo "  - Default state: STAY AWAKE (no auto-lock on boot)"
echo "  - Manual toggle: use the bar indicator or 'omarchy toggle idle'"
