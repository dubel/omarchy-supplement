#!/bin/bash

# Configures mise, which Omarchy uses to install and update agent CLIs.
#
# 1. Claude Code, Codex and OpenCode check for updates every 2 days instead of
#    every 4 hours. Omarchy's /etc/mise/conf.d/omarchy-tools.toml sets
#    auto_update = "4h", and these agents release several times a day, so most
#    launches first downloaded an update (~160 MB for Claude). The override goes
#    in ~/.config/mise/config.toml, which replaces Omarchy's whole entry for the
#    tool, so it repeats its other options.
# 2. A daily systemd user timer runs `mise prune --tools`, removing tool versions
#    nothing uses any more. Omarchy sets upgrade.auto_prune = false, so every
#    update of every mise tool was kept (13 GB, 5.5 GB of it Claude). mise prune
#    keeps versions a running process was started from, so open sessions survive.

set -e

SYSTEMD_USER_DIR="$HOME/.config/systemd/user"
AGENT_TOOLS=(claude codex opencode)
AUTO_UPDATE="2d"

echo "Configuring mise..."

# --- 1. AGENT UPDATE CHECK EVERY 2 DAYS ---
for tool in "${AGENT_TOOLS[@]}"; do
    mise config set --global "tools.$tool.version" latest
    mise config set --global "tools.$tool.lazy" true
    mise config set --global "tools.$tool.auto_update" "$AUTO_UPDATE"
    mise config set --global "tools.$tool.minimum_release_age" 0s
done
echo "Update check set to every $AUTO_UPDATE for ${AGENT_TOOLS[*]} in ~/.config/mise/config.toml"

# --- 2. DAILY PRUNE OF UNUSED TOOL VERSIONS ---
mkdir -p "$SYSTEMD_USER_DIR"

cat > "$SYSTEMD_USER_DIR/mise-prune.service" << 'EOF'
[Unit]
Description=Remove tool versions mise no longer uses

[Service]
Type=oneshot
ExecStart=/usr/bin/mise prune --tools --yes
EOF

cat > "$SYSTEMD_USER_DIR/mise-prune.timer" << 'EOF'
[Unit]
Description=Remove tool versions mise no longer uses, daily

[Timer]
OnCalendar=daily
Persistent=true
RandomizedDelaySec=1h

[Install]
WantedBy=timers.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now mise-prune.timer
echo "Enabled mise-prune.timer (daily mise prune --tools)"

echo ""
echo "mise configured:"
echo "  - Update check for ${AGENT_TOOLS[*]}: every $AUTO_UPDATE"
echo "  - Unused tool versions: pruned daily"
