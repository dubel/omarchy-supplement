# Omarchy Supplement

This repository contains baselining scripts to customize an installation of [Omarchy Linux 4.x (Quattro)](https://omarchy.org/) to suit personal workflow, development, and gaming needs.

**The Major Rule:** All scripts in this repository are written to be **idempotent**. You can safely run them multiple times without breaking the OS or creating duplicate configurations.

## Quick Start (Fresh Install)

Git automatically tracks file execution permissions (`chmod +x`), so you **do not** need to recursively `chmod` the scripts yourself after cloning. Just run the master script:

```bash
# 1. Clone the repository
git clone https://github.com/dubel/omarchy-supplement.git ~/Documents/GitHub/omarchy-supplement

# 2. Enter the directory
cd ~/Documents/GitHub/omarchy-supplement

# 3. Run the master setup script
./install-all.sh
```

## What it does

The `./install-all.sh` script automates setup across the following categories:

### 1. Development Tools
- **Dev Tools & IDEs:** Installs Goland, VS Code, Lazydocker, Lazygit, and Docker Compose.
- **IDE Configurations:** Installs JetBrains keybindings and enforces baseline JSON configurations (Solarized Dark theme + custom 'close all other editors' shortcut on `ctrl+shift+f12`) for both VS Code and Antigravity IDE.
- **Zsh:** Changes default shell to Zsh.
- **Oh My Zsh & P10k:** Installs Oh My Zsh, Powerlevel10k theme (Classic style), Meslo Nerd Font, and essential plugins (`zsh-autosuggestions`, `zsh-syntax-highlighting`) completely non-interactively for both Foot and Alacritty.
- **Node.js:** Installs Node LTS (v20) using Omarchy's built-in `mise`.
- **Golang:** Installs the latest version of Go using Omarchy's built-in `mise`.
- **PostgreSQL:** Installs, initializes the data directory, enables the service, and creates a default DB/user non-interactively.
- **Tmux:** Restores tmux configurations with TPM and auto-start logic for Zsh, and sets the terminal window title to the running program (shown in the bar as e.g. `Foot: Claude`).
- **Hyprland Overrides:** Injects custom input configurations, touchpad gestures, and keybinds using the Omarchy 4.x Lua API (`hyprland-overrides.lua`).

### 2. Applications
- **Chromium:** Configures Chromium to allow Google Account sync using Omarchy's OAuth flags.
- **GitHub CLI:** Installs `gh` and configures Git credential helper.
- **Tools:** GitHub Desktop, Signal, ChatGPT desktop (with Codex), Orca (agent orchestrator), Zed, Slack, Microsoft Teams, and Antigravity IDE.
- **Shelf:** builds [Shelf](https://github.com/dubel/shelf) (a private repo, cloned with `gh` into `~/Work/shelf`) and installs it to `~/.local`: one window for Amazon Kindle purchases (Cloud Reader inside the app), the Calibre library, and a Paperwhite connected over USB (mount, send with EPUB to AZW3 conversion, eject). Installs `calibre`, `udisks2` and `qt6-webengine` with it.

### 3. Web Apps
Installs desktop launchers (accessible via `SUPER + SPACE`) for web applications:
- WhatsApp
- Apple Notes
- iCloud Drive
- Google Calendar

### 4. Gaming
Configures a **Framework 13 (AMD Ryzen AI 7 350 + Radeon 860M)** for gaming:
- **Vulkan & Mesa:** Installation of `mesa-utils` and Vulkan tools.
- **Steam & Proton:** Uses Omarchy's hardware-detecting scripts to install Steam, Heroic, Lutris, and lib32 GPU drivers. Installs ProtonPlus.
- **GameMode:** Configures Feral GameMode (D-Bus activated) and MangoHud.

### 5. Desktop Customization (Omarchy 4.x)
- **Theme:** Downloads a custom milky way wallpaper and applies the Synthwave84 Omarchy theme.
- **Omarchy Shell Bar:** Configures top bar clock format (`d MMMM (dddd)  HH:mm`) via `omarchy bar` and adds an App name widget (`configs/omarchy-plugins/supplement.app-name`) showing the focused application's name, like the macOS menu bar, in place of the built-in Active window widget.
- **Nightlight:** `hyprsunset` warms the screen to 3300K from the real sunset to sunrise at your location. A `nightlight-schedule.timer` (systemd user timer, daily at noon and at login) runs `update-nightlight-schedule.py`, which computes the times with `python-astral` and rewrites `~/.config/hypr/hyprsunset.conf`. Location: coordinates pinned with `omarchy weather location --set <name> lat,lon`, else the IP lookup Omarchy uses for weather (cached for offline days).
- **mise:** Claude Code, Codex and OpenCode check for updates every 2 days instead of Omarchy's 4 hours (`~/.config/mise/config.toml`), and a daily `mise-prune.timer` (systemd user timer) runs `mise prune --tools` to remove tool versions nothing uses any more. Omarchy keeps every old version of every mise tool, which had grown to 13 GB.
- **Screensaver:** Configures infinite Matrix rain via `ttfx` while retaining full Omarchy cursor and dismissal handling.
- **Idle Behavior:** Sets 30-minute lock timeout and boots into stay-awake mode.
- **Browser Shortcuts (macOS-style):** When focused on Chromium or Google Chrome:
  - `SUPER + T` $\rightarrow$ opens a new tab (`Ctrl + T`)
  - `SUPER + W` $\rightarrow$ closes current tab (`Ctrl + W`)
  - `SUPER + SHIFT + T` $\rightarrow$ reopens closed tab (`Ctrl + Shift + T`)
  - `SUPER + R` $\rightarrow$ reloads the page (`Ctrl + R`)
  - `SUPER + Q` $\rightarrow$ closes the entire browser window (Omarchy default)
  In all other applications, system defaults (window tiling/float, window close) remain untouched.
- **Window Switcher (macOS-style):** `SUPER + TAB` opens a switcher with live previews of every window, most recently used first (`configs/omarchy-plugins/supplement.window-switcher`, installed with `./install-omarchy-plugin.sh supplement.window-switcher`). Hold `SUPER` and press `TAB` (or `SHIFT + TAB`) to move, let go of `SUPER` to focus the window; a quick tap goes back to the previous window. Arrows, `Enter`, `Esc` and the mouse work too. It runs inside the Omarchy shell, so it adds no process, and captures previews only while open. Minimized and scratchpad windows are left out. Replaces Omarchy's next/previous workspace on `SUPER + TAB` / `SUPER + SHIFT + TAB`; `SUPER + 1..9` and `SUPER + CTRL + TAB` still switch workspaces. ``SUPER + ` `` offers only the focused app's windows, like ``Cmd + ` ``; Omarchy's Quake console toggle moves from there to ``SUPER + CTRL + ` `` (``SUPER + SHIFT + ` `` still moves a window into it).
- **Go to Folder (macOS-style):** In Files (Folio, Omarchy's file manager), its open/save dialog, and Nautilus, `SUPER + SHIFT + G` opens the path bar (`Ctrl + L`) so you can type a path such as `~/Downloads` or `/etc`, like Finder's `Cmd + Shift + G`. Everywhere else it still launches Signal (Omarchy default).
- **Lock Screen (macOS-style):** `SUPER + CTRL + Q` locks the screen, like `Cmd + Ctrl + Q`. `SUPER + SHIFT + L` locks too; Omarchy's `SUPER + CTRL + L` still works.

## macOS (`macos/`)

Tweaks that bring the Omarchy experience to a Mac live in the `macos/` folder. Each script is idempotent and can be run on its own (do NOT run with sudo):

```bash
./macos/install-all.sh          # everything below, in this order
./macos/install-terminal.sh     # Homebrew, Alacritty + Synthwave84, Powerlevel10k, Dracula tmux, modern CLI tools, mise
./macos/install-dev-tools.sh    # lazygit, lazydocker, GoLand, Docker Desktop
./macos/install-runtimes.sh     # Node.js 20 + latest Go via mise (reuses ./install-nodejs.sh, ./install-golang.sh)
./macos/install-postgresql.sh   # PostgreSQL 18 as a login service, psql on PATH, database named after you
./setup-github-auth.sh          # GitHub CLI + login (shared with Omarchy)
./macos/install-apps.sh         # GitHub Desktop, Signal, Slack, Microsoft Teams, Antigravity
./macos/install-vscode.sh       # VS Code: JetBrains keymap, SynthWave '84, baseline settings, `code` on PATH
./macos/install-zed.sh          # Zed editor
./macos/configure-keyboard.sh   # key repeat like Omarchy (600 ms delay, fast repeat, hold = repeat)
./macos/configure-touchbar.sh   # Touch Bar Macs: always show F1..F12 in VS Code and Zed
```

Apps are installed with Homebrew casks. An app that is already installed in any way (downloaded manually, App Store) is skipped. Some installers (Docker Desktop, Microsoft Teams) ask for your password. Open Docker.app once after installing to accept its license; that also puts `docker` and `docker compose` on `PATH`.

`configure-keyboard.sh` also makes a held key repeat instead of opening the accent popup (like on Linux). To get the popup back: `defaults delete -g ApplePressAndHoldEnabled`. Keyboard changes apply after logging out and back in.

One-liner for the terminal on a fresh Mac:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/dubel/omarchy-supplement/main/macos/install-terminal.sh)"
```

### Terminal

Besides the theme, `install-terminal.sh` also adds `~/.local/bin` to `PATH` (so the Claude Code native install is found), pins Alacritty to the Dock, and gives Alacritty a standard macOS title bar. The script is safe to re-run, but it overwrites `~/.tmux.conf`, `~/.config/alacritty/alacritty.toml` and the Ghostty config, so put any custom changes into the script.

### VS Code

`install-vscode.sh` is the macOS port of `install-ide-configs.sh`. Install VS Code yourself first (any location works, `/Applications` is recommended), then run the script. It:
- installs the JetBrains (IntelliJ) keybindings and SynthWave '84 theme extensions,
- copies `macos/configs/vscode/settings.json` and `keybindings.json` to `~/Library/Application Support/Code/User/` (a differing existing file is first backed up as `*.backup_omarchy.<timestamp>`, so settings you changed in VS Code are not lost),
- links the `code` command to `~/.local/bin/code`,
- does the same for Antigravity IDE if it is installed.

| Action | Shortcut |
|---|---|
| Hide panel + sidebars ("zen", JetBrains *Hide All Tool Windows*) | `Cmd+Shift+F12` (MacBook keyboard: `Fn+Cmd+Shift+F12`) |

Other shortcuts follow the JetBrains (IntelliJ) macOS keymap.

If `Cmd+Shift+A` (Find Action) does nothing, macOS is using it for *Search man Page Index in Terminal*. Disable that in **System Settings → Keyboard → Keyboard Shortcuts → Services → Text**.

### Touch Bar

On a MacBook with a Touch Bar, `configure-touchbar.sh` makes VS Code and Zed always show `F1`..`F12` instead of the media controls (same as **System Settings → Keyboard → Touch Bar Settings**). Add more apps to the `APPS` list in the script by bundle ID (`osascript -e 'id of app "App Name"'`). Applying a change restarts the Touch Bar, which asks for your password once.

### Tmux shortcuts

The prefix is **`Ctrl+Space`** (like Omarchy); `Ctrl+b` works as a fallback. Press the prefix, release it, then press the key.

| Action | Shortcut |
|---|---|
| Switch to window 1..9 | **Left `Option` + `1`..`9`** (no prefix) or prefix, `1`..`9` |
| New window (opens in the current directory) | prefix, `c` |
| Next / previous window | prefix, `n` / `p` |
| Split side by side | prefix, `\|` (default `%` also works) |
| Split stacked (top / bottom) | prefix, `-` (default `"` also works) |
| Move between panes | prefix, arrow keys, or click with the mouse |
| Resize pane | prefix, `Ctrl` + arrow keys, or drag the border with the mouse |
| Zoom pane in / out | prefix, `z` |
| Close pane / window | `exit` or `Ctrl+d`; prefix, `x` (pane) or `&` (window) |
| New named session | prefix, `:`, then `new -s <name>` |
| List and switch sessions / windows | prefix, `s` / `w` |
| Detach (session keeps running) | prefix, `d` |
| Install / update tmux plugins | prefix, `I` |

Notes:
- Opening Alacritty attaches to the `main` tmux session. Exiting or detaching tmux closes the Alacritty window.
- Only the **left** `Option` key acts as Alt in Alacritty. Use the **right** `Option` key to type Polish characters (ą, ę, ś, ...).
- If `Ctrl+Space` does nothing, macOS is probably using it to switch input sources. Disable that in **System Settings → Keyboard → Keyboard Shortcuts → Input Sources**.

### Alacritty window shortcuts

| Action | Shortcut |
|---|---|
| Toggle full screen | `Cmd+Ctrl+F` |
| Fill the screen (macOS window tiling) | `Fn+Ctrl+F` |
| Left / right half of the screen | `Fn+Ctrl+←` / `Fn+Ctrl+→` |
| Restore previous size | `Fn+Ctrl+R` |

## Note on Configs (Dotfiles)

Instead of using `stow` and a separate dotfiles repository, this setup relies directly on **Omarchy's built-in configuration management** (`omarchy-refresh-config`). Customizations specific to this machine (like keyboard layouts, scroll speeds, browser shortcuts) are handled in `hyprland-overrides.lua`.

## Legacy Scripts

Scripts targeting older Omarchy v3 (e.g. Waybar and `.conf` based setups) are archived in the `legacy/` directory.
