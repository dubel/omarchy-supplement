#!/bin/bash

# Install Orca (https://orca.dev), a desktop orchestrator that runs coding agents
# (Claude Code, Codex, ...) side by side, each in its own git worktree.
# stably-orca-bin repackages the official GitHub release AppImage (sha256-pinned);
# upstream ships no Arch package. Updates come through yay, not Orca's self-updater.
# Skip if it or a package providing it (e.g. stably-orca-git) is installed:
# they conflict, and --noconfirm declines the removal.
if pacman -T stably-orca &>/dev/null; then
    echo "Orca is already installed, skipping."
    exit 0
fi

yay -S --noconfirm --needed stably-orca-bin
