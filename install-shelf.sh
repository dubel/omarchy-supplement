#!/bin/bash

# Install Shelf (https://github.com/dubel/shelf, private), a Qt app that shows
# Amazon Kindle purchases, the Calibre library and a USB-connected Kindle in
# one window. It isn't packaged: this clones or updates the repo in
# ~/Work/shelf, builds it, runs its tests and installs it to ~/.local, so it
# appears in the app launcher (SUPER + SPACE).
#
# The repo is private: cloning needs gh to be signed in, which
# setup-github-auth.sh does earlier in install-all.sh.

set -euo pipefail

SHELF_DIR="$HOME/Work/shelf"

# calibre gives calibredb and ebook-convert, udisks2 mounts the Kindle and
# qt6-webengine runs Cloud Reader; the rest builds it.
omarchy-pkg-add calibre udisks2 qt6-webengine \
    base-devel cmake qt6-base qt6-declarative qt6-svg qt6-wayland

if [[ -d "$SHELF_DIR/.git" ]]; then
    # Local work in progress is built as it is, never pulled over.
    if [[ -z "$(git -C "$SHELF_DIR" status --porcelain)" ]]; then
        git -C "$SHELF_DIR" pull --ff-only
    else
        echo "Shelf has local changes in $SHELF_DIR; building them without pulling."
    fi
else
    mkdir -p "$(dirname "$SHELF_DIR")"
    gh repo clone dubel/shelf "$SHELF_DIR"
fi

cd "$SHELF_DIR"
bin/build
bin/test
cmake --install build --prefix "$HOME/.local"

echo "Shelf installed. Open it from the app launcher (SUPER + SPACE)."
