local wezterm = require 'wezterm'
local c = wezterm.config_builder and wezterm.config_builder() or {}

local is_windows = wezterm.target_triple:find 'windows' ~= nil
local is_macos = wezterm.target_triple:find 'apple' ~= nil

-- Initial window dimensions
c.initial_cols = 96
c.initial_rows = 24
c.scrollback_lines = 10000

-- Skip confirmation on close
c.window_close_confirmation = 'NeverPrompt'

-- Extended keyboard protocol (works seamlessly with tmux extkeys & nvim)
c.enable_kitty_keyboard = true

-- Font with cross-platform Nerd Font / monospace fallbacks
c.font = wezterm.font_with_fallback {
  'UbuntuMono NFM',
  'UbuntuMono Nerd Font Mono',
  'JetBrains Mono',
  'Fira Code',
}

-- Color scheme
local materia = wezterm.color.get_builtin_schemes()['Material Darker (base16)']
materia.scrollbar_thumb = '#cccccc' -- Higher-contrast scrollbar thumb
c.colors = materia

-- Appearance & scrollbar
c.window_background_opacity = 0.8
c.window_decorations = is_windows and 'INTEGRATED_BUTTONS|RESIZE' or 'RESIZE'
c.window_padding = { left = 0, right = 15, top = 0, bottom = 0 }
c.enable_scroll_bar = true

-- OS-specific launch menu (no hardcoded usernames)
if is_windows then
  local git_bash = wezterm.home_dir .. '/scoop/apps/git/current/git-bash.exe'
  c.launch_menu = {
    { label = 'PowerShell', args = { 'pwsh.exe' } },
    { label = 'CMD', args = { 'cmd.exe' } },
    { label = 'Git Bash', args = { git_bash } },
  }
elseif is_macos then
  c.launch_menu = {
    { label = 'zsh', args = { '/bin/zsh', '-l' } },
    { label = 'bash', args = { '/bin/bash', '-l' } },
  }
else
  c.launch_menu = {
    { label = 'bash', args = { '/bin/bash', '-l' } },
    { label = 'zsh', args = { '/bin/zsh', '-l' } },
  }
end

-- Keybindings (explicit opt-in; disable defaults to avoid conflicting with tmux/nvim)
c.disable_default_key_bindings = true
local act = wezterm.action
c.keys = {
  -- Tab & window navigation
  { key = 'Tab', mods = 'SHIFT|CTRL', action = act.ActivateTabRelative(1) },
  { key = 'N', mods = 'SHIFT|CTRL', action = act.SpawnWindow },
  { key = 'T', mods = 'SHIFT|CTRL', action = act.ShowLauncher },
  { key = 'Enter', mods = 'SHIFT|CTRL', action = act.ShowLauncherArgs { flags = 'FUZZY|TABS|LAUNCH_MENU_ITEMS' } },
  { key = 'W', mods = 'SHIFT|CTRL', action = act.CloseCurrentTab { confirm = false } },
  { key = 'F11', mods = 'NONE', action = act.ToggleFullScreen },

  -- Font size
  { key = '+', mods = 'SHIFT|CTRL', action = act.IncreaseFontSize },
  { key = '_', mods = 'SHIFT|CTRL', action = act.DecreaseFontSize },
  { key = '0', mods = 'CTRL', action = act.ResetFontSize },

  -- Clipboard
  { key = 'C', mods = 'SHIFT|CTRL', action = act.CopyTo 'Clipboard' },
  { key = 'V', mods = 'SHIFT|CTRL', action = act.PasteFrom 'Clipboard' },

  -- Scrollback
  { key = 'PageUp', mods = 'SHIFT|CTRL', action = act.ScrollByPage(-1) },
  { key = 'PageDown', mods = 'SHIFT|CTRL', action = act.ScrollByPage(1) },
  { key = 'UpArrow', mods = 'SHIFT|CTRL', action = act.ScrollByLine(-1) },
  { key = 'DownArrow', mods = 'SHIFT|CTRL', action = act.ScrollByLine(1) },

  -- Search, copy mode, command palette, reload
  { key = 'F', mods = 'SHIFT|CTRL', action = act.Search 'CurrentSelectionOrEmptyString' },
  { key = 'X', mods = 'SHIFT|CTRL', action = act.ActivateCopyMode },
  { key = 'P', mods = 'SHIFT|CTRL', action = act.ActivateCommandPalette },
  { key = 'R', mods = 'SHIFT|CTRL', action = act.ReloadConfiguration },
}

return c
