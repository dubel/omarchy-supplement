-- Hyprland Lua configuration overrides for Omarchy 4.x
-- Uses the Omarchy Lua API: hl.config(), o.bind(), o.rebind(), o.window(), hl.gesture()

-- Keyboard + touchpad input configuration
hl.config({
  input = {
    -- Use Polish keyboard layout
    kb_layout = "pl",
    kb_options = "compose:caps",

    -- Keyboard repeat speed
    repeat_rate = 40,
    repeat_delay = 600,

    -- Touchpad settings
    touchpad = {
      -- Use natural (inverse) scrolling
      natural_scroll = true,

      -- Use two-finger clicks for right-click instead of lower-right corner
      clickfinger_behavior = true,

      -- Control the speed of your scrolling
      scroll_factor = 0.4,
    },
  },
})

-- Enable touchpad gestures for changing workspaces (3-finger horizontal swipe).
-- Omarchy's default gestures.lua binds 3-finger left/right to discrete r-1/r+1,
-- which runs the opposite way and shadows this one, so unset those first.
hl.gesture({ fingers = 3, direction = "left", action = "unset" })
hl.gesture({ fingers = 3, direction = "right", action = "unset" })
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Scroll faster in the terminal (Foot is default, keep Alacritty as fallback)
o.window("(foot)", { scroll_touchpad = 1.5 })
o.window("(Alacritty)", { scroll_touchpad = 1.5 })

-- ==============================================================================
-- macOS-style browser tab shortcuts for Chromium & Google Chrome
-- ==============================================================================
local function send_keys(mods, key)
  hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
  hl.timer(function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
  end, { timeout = 50, type = "oneshot" })
end

local function is_browser()
  local window = hl.get_active_window()
  local class = ((window and window.class) or ""):lower()
  return class:match("chromium") or class:match("chrome")
end

-- SUPER + T -> New tab in browser (Ctrl+T) or toggle floating elsewhere
o.rebind("SUPER + T", "Browser new tab or toggle float", function()
  if is_browser() then
    send_keys("CTRL", "T")
  else
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
  end
end)

-- SUPER + W -> Close tab in browser (Ctrl+W) or close window elsewhere
-- (Note: SUPER + Q still closes the whole browser window, matching macOS Cmd+Q)
o.rebind("SUPER + W", "Browser close tab or close window", function()
  if is_browser() then
    send_keys("CTRL", "W")
  else
    hl.dispatch(hl.dsp.window.close())
  end
end)

-- SUPER + SHIFT + T -> Reopen closed tab in browser (Ctrl+Shift+T)
o.rebind("SUPER + SHIFT + T", "Browser reopen closed tab", function()
  if is_browser() then
    send_keys("CTRL SHIFT", "T")
  end
end)

-- SUPER + R -> Reload page in browser (Ctrl+R), like macOS Cmd+R
o.rebind("SUPER + R", "Browser reload page", function()
  if is_browser() then
    send_keys("CTRL", "R")
  end
end)

-- SUPER + SHIFT + G -> Go to folder in the file manager, like macOS Finder Cmd+Shift+G.
-- Ctrl+L opens the path bar in Files (folio, Omarchy's file manager), in its
-- open/save dialog (folio-chooser) and in Nautilus, so typing (e.g. ~/Downloads
-- or /etc/hosts) goes there. Elsewhere the key keeps Omarchy's default and
-- launches Signal.
local file_manager_classes = {
  ["folio"] = true,
  ["folio-chooser"] = true,
  ["org.gnome.nautilus"] = true,
}

o.rebind("SUPER + SHIFT + G", "Go to folder in Files or Signal", function()
  local window = hl.get_active_window()
  local class = ((window and window.class) or ""):lower()
  if file_manager_classes[class] then
    send_keys("CTRL", "L")
  else
    hl.exec_cmd("omarchy-launch-signal")
  end
end)

-- ==============================================================================
-- macOS-style window switcher (SUPER + TAB, SUPER + `)
-- ==============================================================================
-- Drives the supplement.window-switcher shell plugin through Hyprland global
-- shortcuts, so no process starts per keypress. Replaces Omarchy's next and
-- previous workspace on SUPER + TAB / SUPER + SHIFT + TAB; SUPER + 1..9 and
-- SUPER + CTRL + TAB (former workspace) still switch workspaces.
local window_switcher_held = false

local function window_switcher(action)
  hl.dispatch(hl.dsp.global("supplement:window-switcher-" .. action))
end

o.rebind("SUPER + TAB", "Window switcher", function()
  window_switcher_held = true
  window_switcher("next")
end)

o.rebind("SUPER + SHIFT + TAB", "Window switcher backwards", function()
  window_switcher_held = true
  window_switcher("prev")
end)

-- SUPER + ` -> Switch between the focused app's windows, like macOS Cmd+`.
-- Omarchy's Quake console toggle moves from SUPER + ` to SUPER + CTRL + `;
-- SUPER + SHIFT + ` still moves a window into the Quake console.
o.rebind("SUPER + grave", "Window switcher for the focused app", function()
  window_switcher_held = true
  window_switcher("app-next")
end)

o.rebind("SUPER + CTRL + grave", "Toggle Quake console", hl.dsp.workspace.toggle_special("qconsole"))

-- Letting go of SUPER focuses the selected window. Like the release half of
-- Omarchy's o.bind_hold, the release binds are transparent, ignore modifiers and
-- don't consume the key, so they still fire after Tab was released and never take
-- SUPER away from apps; they act only after a SUPER + TAB press.
local function window_switcher_release()
  if window_switcher_held then
    window_switcher_held = false
    window_switcher("confirm")
  end
end

for _, key in ipairs({ "Super_L", "Super_R" }) do
  hl.bind(key, window_switcher_release, { release = true, transparent = true, ignore_mods = true, non_consuming = true })
end

-- Same rule as Omarchy's default/hypr/bindings/clipboard.lua: a window counts as
-- a terminal when it carries the "terminal" tag from default/hypr/apps/terminals.lua.
-- Dynamic tags carry a trailing "*".
local function is_terminal()
  local window = hl.get_active_window()
  for _, tag in ipairs((window and window.tags) or {}) do
    if tag:gsub("%*$", "") == "terminal" then
      return true
    end
  end
  return false
end

-- Scrollback search key per terminal. Ctrl+F in a terminal is forward-char.
-- Anything else tagged terminal (foot, org.omarchy.* / TUI.* windows opened through
-- xdg-terminal-exec, which defaults to foot) uses foot's Ctrl+Shift+R.
local function send_terminal_search()
  local window = hl.get_active_window()
  local class = ((window and window.class) or ""):lower()
  if class == "alacritty" or class == "com.mitchellh.ghostty" then
    send_keys("CTRL SHIFT", "F")
  elseif class == "kitty" then
    send_keys("CTRL SHIFT", "slash")
  else
    send_keys("CTRL SHIFT", "R")
  end
end

-- SUPER + F -> Find (Ctrl+F) in any app, like macOS Cmd+F; scrollback search in terminals
o.rebind("SUPER + F", "Find (Ctrl+F)", function()
  if is_terminal() then
    send_terminal_search()
  else
    send_keys("CTRL", "F")
  end
end)

-- SUPER + CTRL + F -> Full screen in any app, like macOS Cmd+Ctrl+F
o.rebind("SUPER + CTRL + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

-- SUPER + CTRL + SHIFT + F -> Tiled full screen (moved off SUPER + CTRL + F)
o.rebind("SUPER + CTRL + SHIFT + F", "Tiled full screen", "omarchy-hyprland-window-tiled-fullscreen-toggle")

-- SUPER + Z -> Undo (Ctrl+Z) in any app, like macOS Cmd+Z
-- (skipped in terminals, where Ctrl+Z suspends the running process)
o.rebind("SUPER + Z", "Undo (Ctrl+Z)", function()
  if not is_terminal() then
    send_keys("CTRL", "Z")
  end
end)

-- SUPER + SHIFT + Z -> Redo (Ctrl+Shift+Z) in any app, like macOS Cmd+Shift+Z
-- (skipped in terminals, matching SUPER + Z)
o.rebind("SUPER + SHIFT + Z", "Redo (Ctrl+Shift+Z)", function()
  if not is_terminal() then
    send_keys("CTRL SHIFT", "Z")
  end
end)

-- SUPER + CTRL + Q -> Lock screen, like macOS Cmd+Ctrl+Q.
-- SUPER + SHIFT + L locks too; Omarchy's SUPER + CTRL + L still works.
o.bind("SUPER + CTRL + Q", "Lock system", "omarchy-system-lock")
o.bind("SUPER + SHIFT + L", "Lock system", "omarchy-system-lock")
