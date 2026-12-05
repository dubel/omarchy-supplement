#!/usr/bin/env bash
# Shared helpers for macos/*.sh scripts. Source it: source "$SCRIPT_DIR/lib.sh"

info()    { echo -e "\033[0;34m[INFO]\033[0m $1"; }
success() { echo -e "\033[0;32m[SUCCESS]\033[0m $1"; }
warn()    { echo -e "\033[1;33m[WARN]\033[0m $1"; }
die()     { echo -e "\033[0;31m[ERROR]\033[0m $1" >&2; exit 1; }

[[ "$(uname -s)" == "Darwin" ]] || die "This script is intended for macOS."
[[ $EUID -ne 0 ]] || die "Do NOT run this script with sudo."

# Put Homebrew on PATH for this process (it may have been installed moments ago).
if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

require_brew() {
    command -v brew &>/dev/null || die "Homebrew not found. Run macos/install-terminal.sh first (it installs Homebrew)."
}

# app_installed "App Name" -> true if App Name.app is in /Applications, ~/Applications or anywhere Spotlight knows.
app_installed() {
    local name="$1"
    [[ -d "/Applications/$name.app" || -d "$HOME/Applications/$name.app" ]] && return 0
    [[ -n "$(mdfind "kMDItemContentType == 'com.apple.application-bundle' && kMDItemFSName == '$name.app'" 2>/dev/null | head -n 1)" ]]
}

# install_cask <cask> "App Name": skipped if the app is already installed in any way
# (manually, App Store, another cask variant), so it never clashes with an existing install.
install_cask() {
    local cask="$1" name="$2"
    if app_installed "$name"; then
        info "$name is already installed."
        return 0
    fi
    info "Installing $name ($cask)..."
    if brew install --cask "$cask"; then
        success "$name installed."
    else
        warn "Could not install $name ($cask)."
    fi
}

# install_formulae <formula>... : installs only the missing ones.
install_formulae() {
    local f missing=()
    for f in "$@"; do
        brew list --formula "$f" &>/dev/null || missing+=("$f")
    done
    if [[ ${#missing[@]} -eq 0 ]]; then
        info "Already installed: $*"
    else
        info "Installing: ${missing[*]}"
        brew install "${missing[@]}"
    fi
}
