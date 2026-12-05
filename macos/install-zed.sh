#!/usr/bin/env bash
# Install Zed editor on macOS (port of ../install-zed.sh).
# Idempotent: skipped if Zed is already installed (via Homebrew or manually).
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
require_brew

install_cask zed "Zed"
