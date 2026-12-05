#!/usr/bin/env bash

# Install Zed editor on macOS (port of ../install-zed.sh).
# Idempotent: skipped if Zed is already installed (via Homebrew or manually).

set -e

info()    { echo -e "\033[0;34m[INFO]\033[0m $1"; }
success() { echo -e "\033[0;32m[SUCCESS]\033[0m $1"; }

if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "This script is intended for macOS. On Omarchy use ../install-zed.sh." >&2
    exit 1
fi

if [[ -d "/Applications/Zed.app" || -d "$HOME/Applications/Zed.app" ]] \
    || [[ -n "$(mdfind "kMDItemCFBundleIdentifier == 'dev.zed.Zed'" 2>/dev/null | head -n 1)" ]]; then
    info "Zed is already installed."
    exit 0
fi

if ! command -v brew &>/dev/null; then
    echo "Homebrew not found. Run ./install-terminal.sh first (it installs Homebrew)." >&2
    exit 1
fi

info "Installing Zed via Homebrew..."
brew install --cask zed
success "Zed installed (the 'zed' command is on PATH)."
