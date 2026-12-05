#!/usr/bin/env bash
# Desktop apps on macOS (port of ../install-{github-desktop,signal,slack,teams,antigravity}.sh).
# Apps that are already installed in any way (manually, App Store) are skipped.
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
require_brew

install_cask github          "GitHub Desktop"
install_cask signal          "Signal"
install_cask slack           "Slack"
install_cask microsoft-teams "Microsoft Teams"
install_cask antigravity     "Antigravity"
