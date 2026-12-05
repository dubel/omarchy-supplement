#!/usr/bin/env bash

# ==============================================================================
# VS Code on macOS, configured like on Omarchy (port of ../install-ide-configs.sh)
# - JetBrains (IntelliJ) keybindings + SynthWave '84 theme extensions
# - Baseline settings.json / keybindings.json from macos/configs/vscode/
# - `code` command on PATH (~/.local/bin/code)
# Also applied to Antigravity IDE if it is installed.
# Idempotent: safe to re-run. A differing existing config is backed up
# (*.backup_omarchy.<timestamp>) before the baseline is written.
# ==============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_CONFIG_DIR="$SCRIPT_DIR/configs/vscode"
EXTENSIONS=(
    k--kato.intellij-idea-keybindings
    RobbOwen.synthwave-vscode
)

info()    { echo -e "\033[0;34m[INFO]\033[0m $1"; }
success() { echo -e "\033[0;32m[SUCCESS]\033[0m $1"; }
warn()    { echo -e "\033[1;33m[WARN]\033[0m $1"; }

if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "This script is intended for macOS. On Omarchy use ../install-ide-configs.sh." >&2
    exit 1
fi

# Find an app bundle by bundle id: /Applications, ~/Applications, then Spotlight.
find_app() {
    local name="$1" bundle_id="$2" path
    for path in "/Applications/$name.app" "$HOME/Applications/$name.app"; do
        [[ -d "$path" ]] && { echo "$path"; return 0; }
    done
    path="$(mdfind "kMDItemCFBundleIdentifier == '$bundle_id'" 2>/dev/null | head -n 1)"
    [[ -n "$path" && -d "$path" ]] && { echo "$path"; return 0; }
    return 1
}

# Copy a baseline file. If the existing file differs (e.g. you changed settings in
# VS Code since the last run), it is backed up with a timestamp first, so nothing is lost.
# Re-running with no changes in between does nothing.
install_file() {
    local src="$1" dst="$2" backup
    if [[ -f "$dst" ]] && cmp -s "$src" "$dst"; then
        return 0
    fi
    if [[ -f "$dst" ]]; then
        backup="$dst.backup_omarchy.$(date +%Y%m%d-%H%M%S)"
        cp "$dst" "$backup"
        info "Backed up existing $(basename "$dst") -> $backup"
    fi
    cp "$src" "$dst"
}

# configure_ide <display name> <cli path> <user config dir>
configure_ide() {
    local name="$1" cli="$2" user_dir="$3" ext

    info "Installing extensions for $name..."
    for ext in "${EXTENSIONS[@]}"; do
        "$cli" --install-extension "$ext" --force >/dev/null 2>&1 \
            && echo "  -> $ext" \
            || warn "Could not install $ext for $name."
    done

    info "Applying baseline settings to $user_dir..."
    mkdir -p "$user_dir"
    install_file "$REPO_CONFIG_DIR/settings.json"    "$user_dir/settings.json"
    install_file "$REPO_CONFIG_DIR/keybindings.json" "$user_dir/keybindings.json"
    success "$name configured."
}

# 1. VS Code
if VSCODE_APP="$(find_app "Visual Studio Code" "com.microsoft.VSCode")"; then
    info "Found VS Code at $VSCODE_APP"
    if [[ "$VSCODE_APP" == "$HOME/Downloads/"* ]]; then
        warn "VS Code runs from ~/Downloads. Move it to /Applications so it can auto-update."
    fi
    VSCODE_CLI="$VSCODE_APP/Contents/Resources/app/bin/code"

    # `code` on PATH (like on Omarchy). ~/.local/bin is added to PATH by install-terminal.sh.
    mkdir -p "$HOME/.local/bin"
    ln -sf "$VSCODE_CLI" "$HOME/.local/bin/code"
    info "Linked 'code' command -> ~/.local/bin/code"

    configure_ide "VS Code" "$VSCODE_CLI" "$HOME/Library/Application Support/Code/User"
else
    warn "VS Code not found. Install it from https://code.visualstudio.com and re-run this script."
fi

# 2. Antigravity IDE (optional, same VS Code base)
if ANTIGRAVITY_APP="$(find_app "Antigravity" "com.google.antigravity")"; then
    ANTIGRAVITY_CLI="$(ls "$ANTIGRAVITY_APP"/Contents/Resources/app/bin/* 2>/dev/null | grep -v -E '\.(cmd|ps1)$' | head -n 1)"
    if [[ -x "$ANTIGRAVITY_CLI" ]]; then
        configure_ide "Antigravity IDE" "$ANTIGRAVITY_CLI" "$HOME/Library/Application Support/Antigravity/User"
    else
        warn "Antigravity found at $ANTIGRAVITY_APP, but its CLI was not, skipping."
    fi
fi

echo ""
echo "Shortcuts:"
echo "  Cmd+Shift+F12   hide panel + sidebars (\"zen\", JetBrains Hide All Tool Windows)"
echo "                  on a MacBook keyboard: Fn+Cmd+Shift+F12"
echo "  Other shortcuts follow the JetBrains (IntelliJ) macOS keymap."
echo "Restart VS Code if it was open."
