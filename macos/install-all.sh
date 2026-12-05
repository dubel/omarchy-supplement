#!/usr/bin/env bash

# Master setup script for macOS: tweaks that bring the Omarchy experience to a Mac.
# All scripts are idempotent. Do NOT run with sudo.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=========================================================="
echo "         Omarchy Supplement Setup (macOS)                 "
echo "=========================================================="
echo ""

echo "--- [1/4] Terminal (Alacritty, tmux, Oh My Zsh) ---"
"$SCRIPT_DIR/install-terminal.sh"

echo ""
echo "--- [2/4] VS Code ---"
"$SCRIPT_DIR/install-vscode.sh"

echo ""
echo "--- [3/4] Zed ---"
"$SCRIPT_DIR/install-zed.sh"

echo ""
echo "--- [4/4] Touch Bar (F-keys in VS Code and Zed) ---"
"$SCRIPT_DIR/configure-touchbar.sh"

echo ""
echo "=========================================================="
echo "    macOS setup complete! 🎉                              "
echo "=========================================================="
