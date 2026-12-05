#!/usr/bin/env bash

# ==============================================================================
# Touch Bar: always show F1..F12 in selected apps (IDE shortcuts need F-keys).
# Same as System Settings > Keyboard > Touch Bar Settings > "Show function keys"
# per app. Skipped on Macs without a Touch Bar.
# Idempotent: apps already on the list are left alone, and the Touch Bar is only
# restarted (needs your password) when something changed.
# ==============================================================================

set -e

# Bundle IDs of apps that should always show F-keys.
# Find an app's ID with: osascript -e 'id of app "App Name"'
APPS=(
    com.microsoft.VSCode
    dev.zed.Zed
)

info()    { echo -e "\033[0;34m[INFO]\033[0m $1"; }
success() { echo -e "\033[0;32m[SUCCESS]\033[0m $1"; }
warn()    { echo -e "\033[1;33m[WARN]\033[0m $1"; }

if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "This script is intended for macOS." >&2
    exit 1
fi

if ! pgrep -qx TouchBarServer; then
    info "No Touch Bar on this Mac, skipping."
    exit 0
fi

changed=0
for app in "${APPS[@]}"; do
    if defaults read com.apple.touchbar.agent PresentationModePerApp 2>/dev/null \
        | grep -q "\"$app\" = functionKeys;"; then
        info "$app already shows F-keys on the Touch Bar."
    else
        defaults write com.apple.touchbar.agent PresentationModePerApp -dict-add "$app" functionKeys
        info "$app now shows F-keys on the Touch Bar."
        changed=1
    fi
done

if [[ $changed -eq 1 ]]; then
    info "Restarting the Touch Bar to apply (sudo password may be requested)..."
    pkill -x ControlStrip 2>/dev/null || true
    if sudo pkill -x TouchBarServer; then
        success "Touch Bar restarted."
    else
        warn "Could not restart the Touch Bar. Log out and back in to apply."
    fi
fi
