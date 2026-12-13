#!/bin/bash

# Installs an Omarchy shell plugin from this repo (configs/omarchy-plugins/<id>)
# into ~/.config/omarchy/plugins/<id> and enables it.
# Usage: ./install-omarchy-plugin.sh <plugin-id>
#
# Files are always refreshed; enabling only happens when off, so reruns don't
# touch a bar widget's placement.

set -e

PLUGIN_ID="$1"
if [ -z "$PLUGIN_ID" ]; then
    echo "Usage: $0 <plugin-id>"
    exit 1
fi

PLUGIN_SRC="$(cd "$(dirname "$0")" && pwd)/configs/omarchy-plugins/$PLUGIN_ID"
PLUGIN_DEST="$HOME/.config/omarchy/plugins/$PLUGIN_ID"

if [ ! -d "$PLUGIN_SRC" ]; then
    echo "Error: plugin not found at $PLUGIN_SRC"
    exit 1
fi

plugin_enabled() {
    omarchy-shell shell listPlugins | jq -e --arg id "$1" 'any(.[]; .id == $id and .enabled)' >/dev/null
}

# The shell caches loaded QML, so a changed plugin only takes effect after a
# shell restart; a first install is picked up by the rescan below.
RESTART=0
if [ -d "$PLUGIN_DEST" ] && ! diff -rq "$PLUGIN_SRC" "$PLUGIN_DEST" >/dev/null; then
    RESTART=1
fi
mkdir -p "$PLUGIN_DEST"
cp -a "$PLUGIN_SRC/." "$PLUGIN_DEST/"
omarchy-shell shell rescanPlugins >/dev/null
for _ in $(seq 40); do
    omarchy-plugin-list --json | jq -e --arg id "$PLUGIN_ID" 'any(.[]; .id == $id)' >/dev/null && break
    sleep 0.05
done

if plugin_enabled "$PLUGIN_ID"; then
    echo "Plugin $PLUGIN_ID already enabled."
else
    omarchy plugin enable "$PLUGIN_ID"
fi
if [ "$RESTART" = 1 ]; then
    echo "Plugin $PLUGIN_ID changed, restarting the Omarchy shell..."
    omarchy restart shell
fi
