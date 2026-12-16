#!/bin/bash

# Configure a nightlight that follows the real sunset and sunrise for Omarchy 4.x (Quattro).
# Omarchy 4.x natively uses hyprsunset for blue light filtering and screen warmth.
# hyprsunset only knows fixed clock times (~/.config/hypr/hyprsunset.conf), so a daily
# systemd user timer runs update-nightlight-schedule.py, which computes today's sunrise
# and sunset for the current location and rewrites that file.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UPDATER="$SCRIPT_DIR/update-nightlight-schedule.py"
AUTOSTART_LUA="$HOME/.config/hypr/autostart.lua"
SYSTEMD_USER_DIR="$HOME/.config/systemd/user"

echo "Configuring Omarchy nightlight to follow sunset and sunrise..."

# 1. Sun position calculations
if ! pacman -Q python-astral &>/dev/null; then
    omarchy pkg add python-astral
fi

# 2. Daily timer that rewrites the hyprsunset schedule.
# Noon, when the screen is not tinted, so the hyprsunset restart is invisible.
# Persistent=true catches up after the laptop was off or suspended over noon.
# KillMode=process keeps the hyprsunset the updater relaunches alive after it exits.
mkdir -p "$SYSTEMD_USER_DIR"

cat > "$SYSTEMD_USER_DIR/nightlight-schedule.service" << EOF
[Unit]
Description=Set the hyprsunset schedule to today's sunrise and sunset
After=network-online.target

[Service]
Type=oneshot
KillMode=process
ExecStart=/usr/bin/python3 $UPDATER
EOF

cat > "$SYSTEMD_USER_DIR/nightlight-schedule.timer" << 'EOF'
[Unit]
Description=Set the hyprsunset schedule to today's sunrise and sunset, daily

[Timer]
OnCalendar=*-*-* 12:00
OnStartupSec=1min
Persistent=true

[Install]
WantedBy=timers.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now nightlight-schedule.timer
echo "Enabled nightlight-schedule.timer (daily at noon and at login)"

# 3. Ensure hyprsunset autostarts with Hyprland
if [ -f "$AUTOSTART_LUA" ]; then
    MARKER='o.launch_on_start("hyprsunset")'
    if ! grep -qF -- "$MARKER" "$AUTOSTART_LUA"; then
        echo "" >> "$AUTOSTART_LUA"
        echo "-- Start hyprsunset daemon for scheduled nightlight" >> "$AUTOSTART_LUA"
        echo "$MARKER" >> "$AUTOSTART_LUA"
        echo "Added hyprsunset to $AUTOSTART_LUA"
    else
        echo "hyprsunset already configured in $AUTOSTART_LUA"
    fi
fi

# 4. Write today's schedule now (restarts hyprsunset only in daylight)
python3 "$UPDATER"

echo "Nightlight configured: warm from sunset to sunrise at your location."
echo "Location comes from 'omarchy weather location' (pin one with --set <name> lat,lon)."
echo "Tip: You can manually toggle nightlight on/off anytime with 'omarchy toggle nightlight'."
