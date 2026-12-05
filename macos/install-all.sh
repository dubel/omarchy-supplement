#!/usr/bin/env bash

# Master setup script for macOS: tweaks that bring the Omarchy experience to a Mac.
# All scripts are idempotent. Do NOT run with sudo.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STEPS=(
    "Terminal (Homebrew, Alacritty, tmux, Oh My Zsh, mise)|$SCRIPT_DIR/install-terminal.sh"
    "Dev tools (lazygit, lazydocker, GoLand, Docker Desktop)|$SCRIPT_DIR/install-dev-tools.sh"
    "Node.js and Go (mise)|$SCRIPT_DIR/install-runtimes.sh"
    "PostgreSQL|$SCRIPT_DIR/install-postgresql.sh"
    "GitHub CLI and authentication|$SCRIPT_DIR/../setup-github-auth.sh"
    "Apps (GitHub Desktop, Signal, Slack, Teams, Antigravity)|$SCRIPT_DIR/install-apps.sh"
    "VS Code (and Antigravity IDE config)|$SCRIPT_DIR/install-vscode.sh"
    "Zed|$SCRIPT_DIR/install-zed.sh"
    "Keyboard (key repeat like Omarchy)|$SCRIPT_DIR/configure-keyboard.sh"
    "Touch Bar (F-keys in VS Code and Zed)|$SCRIPT_DIR/configure-touchbar.sh"
)

echo "=========================================================="
echo "         Omarchy Supplement Setup (macOS)                 "
echo "=========================================================="

for i in "${!STEPS[@]}"; do
    title="${STEPS[$i]%%|*}"
    script="${STEPS[$i]##*|}"
    echo ""
    echo "--- [$((i + 1))/${#STEPS[@]}] $title ---"
    "$script"
    # Homebrew may have just been installed by the first step; later steps need it on PATH.
    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
done

echo ""
echo "=========================================================="
echo "    macOS setup complete! 🎉                              "
echo "=========================================================="
