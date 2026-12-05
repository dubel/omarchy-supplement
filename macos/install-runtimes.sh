#!/usr/bin/env bash
# Node.js 20 and latest Go via mise, reusing the Omarchy scripts
# (../install-nodejs.sh, ../install-golang.sh). mise is installed via Homebrew if missing.
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
require_brew

install_formulae mise
# mise shims on PATH so the scripts below can report `node --version` / `go version`
export PATH="$HOME/.local/share/mise/shims:$PATH"
"$SCRIPT_DIR/../install-nodejs.sh"
"$SCRIPT_DIR/../install-golang.sh"
