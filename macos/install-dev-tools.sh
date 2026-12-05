#!/usr/bin/env bash
# Dev tools on macOS (port of ../install-dev-tools.sh): lazygit, lazydocker, GoLand,
# Docker Desktop (includes docker compose). VS Code has its own script.
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
require_brew

install_formulae lazygit lazydocker
install_cask goland "GoLand"
install_cask docker-desktop "Docker"

if ! command -v docker &>/dev/null; then
    warn "Open Docker.app once to accept the license; it then adds 'docker' and 'docker compose' to PATH."
fi
