local wezterm = require("wezterm")
local platform = require("utils.platform")
local act = wezterm.action

local config = wezterm.config_builder()

-- El esquema que tienes activo actualmente
config.color_scheme = "Atelier Estuary (base16)"

-- Colores de la barra de pestañas derivados del esquema activo
local scheme = wezterm.get_builtin_color_schemes()[config.color_scheme] or {}
local bar_bg = scheme.background or '#22221b' -- base00
local bar_fg = scheme.foreground or '#929181' -- base05
local active_bg = '#302f27' -- base01

-- ============================================================================
-- 1. Dominio por defecto y Optimización de Rejilla
-- ============================================================================
-- Windows: usar el primer dominio WSL disponible. Linux/macOS: dominio local (nil).
if platform.is_win then
  local domains = wezterm.default_wsl_domains()
  if #domains > 0 then
    config.default_domain = domains[1].name
  end
elseif platform.is_linux then
  -- Linux: usar fish como shell por defecto (si está instalado).
  config.default_prog = { 'fish', '-l' }
end
config.term = "xterm-256color"
config.unicode_version = 14

-- ============================================================================
-- 2. Fuente con Soporte de Iconos Completo (Nerd Font)
-- ============================================================================
-- Fallback de emoji: Segoe UI Emoji en Windows/macOS, Noto Color Emoji en Linux.
local emoji_family = platform.is_linux and "Noto Color Emoji" or "Segoe UI Emoji"
config.font = wezterm.font_with_fallback({
  { family = 'JetBrainsMono Nerd Font', weight = 'Medium' },
  { family = emoji_family, weight = 'Regular' }
})
config.font_size = 9.5
config.hide_tab_bar_if_only_one_tab = false -- Muestra la barra siempre para ver tus pestañas

-- ============================================================================
-- 3. Atajos de teclado originales
-- ============================================================================
config.leader = {
        key = "Space",
        mods = "CTRL|SHIFT",
        timeout_milliseconds = 1000,
}

local mod = {}
if platform.is_mac then
        mod.PRIMARY = "SUPER"
        mod.PRIMARY_REV = "SUPER|SHIFT"
        mod.TAB_NUM = "SUPER"
elseif platform.is_win or platform.is_linux then
        mod.PRIMARY = "CTRL|SHIFT"
        mod.PRIMARY_REV = "CTRL|ALT"
        mod.TAB_NUM = "ALT"
end

config.keys = {
        -- F-keys
        { key = "F1", mods = "NONE", action = act.ActivateCopyMode },
        { key = "F2", mods = "NONE", action = act.ActivateCommandPalette },
        { key = "F3", action = act.ShowLauncher },
        { key = "F4", action = act.ShowLauncherArgs({ flags = "FUZZY|TABS" }) },
        { key = "F5", action = act.ShowLauncherArgs({ flags = "FUZZY|WORKSPACES" }) },
        { key = "F11", action = act.ToggleFullScreen },
        { key = "F12", action = act.ShowDebugOverlay },

        -- Clipboard
        { key = "c", mods = "CTRL|SHIFT", action = act.CopyTo("Clipboard") },
        { key = "v", mods = "CTRL|SHIFT", action = act.PasteFrom("Clipboard") },

        -- Tab management
        { key = "t", mods = mod.PRIMARY, action = act.SpawnTab("DefaultDomain") },
        { key = "w", mods = mod.PRIMARY, action = act.CloseCurrentPane({ confirm = false }) },

        -- Tab navigation
        { key = "Tab", mods = "CTRL", action = act.ActivateTabRelative(1) },
        { key = "Tab", mods = "CTRL|SHIFT", action = act.ActivateTabRelative(-1) },

        -- Activate tab by number
        { key = "1", mods = mod.TAB_NUM, action = act.ActivateTab(0) },
        { key = "2", mods = mod.TAB_NUM, action = act.ActivateTab(1) },
        { key = "3", mods = mod.TAB_NUM, action = act.ActivateTab(2) },
        { key = "4", mods = mod.TAB_NUM, action = act.ActivateTab(3) },
        { key = "5", mods = mod.TAB_NUM, action = act.ActivateTab(4) },
        { key = "6", mods = mod.TAB_NUM, action = act.ActivateTab(5) },
        { key = "7", mods = mod.TAB_NUM, action = act.ActivateTab(6) },
        { key = "8", mods = mod.TAB_NUM, action = act.ActivateTab(7) },
        { key = "9", mods = mod.TAB_NUM, action = act.ActivateTab(-1) },

        -- Window management
        { key = "n", mods = mod.PRIMARY, action = act.SpawnWindow },
        {
                key = "m",
                mods = mod.PRIMARY_REV,
                action = wezterm.action_callback(function(window, pane)
                        window:maximize()
                end),
        },

        -- Split panes
        {
                key = "d",
                mods = mod.PRIMARY,
                action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }),
        },
        { key = "e", mods = mod.PRIMARY, action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },

        -- Pane zoom/close
        { key = "Enter", mods = mod.PRIMARY, action = act.TogglePaneZoomState },
        { key = "x", mods = mod.PRIMARY, action = act.CloseCurrentPane({ confirm = false }) },

        -- Vim-style pane navigation (Ctrl+Alt+h/j/k/l)
        { key = "k", mods = mod.PRIMARY_REV, action = act.ActivatePaneDirection("Up") },
        { key = "j", mods = mod.PRIMARY_REV, action = act.ActivatePaneDirection("Down") },
        { key = "h", mods = mod.PRIMARY_REV, action = act.ActivatePaneDirection("Left") },
        { key = "l", mods = mod.PRIMARY_REV, action = act.ActivatePaneDirection("Right") },

        -- Scroll
        { key = "PageUp", mods = "NONE", action = act.ScrollByPage(-0.75) },
        { key = "PageDown", mods = "NONE", action = act.ScrollByPage(0.75) },
        { key = "Home", mods = "NONE", action = act.ScrollToTop },
        { key = "End", mods = "NONE", action = act.ScrollToBottom },

        -- Resize font (Ctrl+Alt+f, then k/j/r)
        {
                key = "f",
                mods = "LEADER",
                action = act.ActivateKeyTable({
                        name = "resize_font",
                        one_shot = false,
                        timeout_milliseconds = 2000,
                }),
        },

        -- Resize pane (Ctrl+Shift+Space+r, then h/j/k/l/arrows)
        {
                key = "r",
                mods = "LEADER",
                action = act.ActivateKeyTable({
                        name = "resize_pane",
                        one_shot = false,
                        timeout_milliseconds = 2500,
                        until_unknown = true,
                }),
        },

        -- Rotate panes / pane select
        { key = "t", mods = "LEADER", action = act.RotatePanes("Clockwise") },
        { key = "q", mods = "LEADER", action = act.RotatePanes("CounterClockwise") },
        { key = "s", mods = "LEADER", action = act.PaneSelect { mode = 'SwapWithActive' } },
        { key = "n", mods = "LEADER", action = act.PaneSelect { mode = 'MoveToNewTab' } },
}

if platform.is_mac then
        table.insert(config.keys, { key = "c", mods = "SUPER", action = act.CopyTo("Clipboard") })
        table.insert(config.keys, { key = "v", mods = "SUPER", action = act.PasteFrom("Clipboard") })
end

config.key_tables = {
        resize_font = {
                { key = "k", action = act.IncreaseFontSize },
                { key = "j", action = act.DecreaseFontSize },
                { key = "r", action = act.ResetFontSize },
                { key = "Escape", action = "PopKeyTable" },
                { key = "q", action = 'PopKeyTable' },
        },
        resize_pane = {
                { key = "k", action = act.AdjustPaneSize({ "Up", 3 }) },
                { key = "j", action = act.AdjustPaneSize({ "Down", 3 }) },
                { key = "h", action = act.AdjustPaneSize({ "Left", 3 }) },
                { key = "l", action = act.AdjustPaneSize({ "Right", 3 }) },
                { key = "UpArrow", action = act.AdjustPaneSize({ "Up", 3 }) },
                { key = "DownArrow", action = act.AdjustPaneSize({ "Down", 3 }) },
                { key = "LeftArrow", action = act.AdjustPaneSize({ "Left", 3 }) },
                { key = "RightArrow", action = act.AdjustPaneSize({ "Right", 3 }) },
                { key = "Escape", action = "PopKeyTable" },
                { key = "q", action = "PopKeyTable" },
        },
}

-- ============================================================================
-- 🎛️ Estructura y Colores de las Pestañas (Estilo Atelier Estuary)
-- ============================================================================
config.use_fancy_tab_bar = false
config.tab_max_width = 6
config.tab_bar_at_bottom = false

config.colors = {
  tab_bar = {
    background = bar_bg,
    active_tab = {
      bg_color = active_bg,
      fg_color = bar_fg,
      intensity = 'Bold',
    },
    inactive_tab = {
      bg_color = bar_bg,
      fg_color = bar_fg,
    },
    new_tab = {
      bg_color = bar_bg,
      fg_color = bar_fg,
    },
  },
}

wezterm.on('format-tab-title', function(tab, tabs, panes, config, hover, max_width)
  local number = tostring(tab.tab_index + 1)
  local pad = 2

  if #number > 1 then
    pad = 1
  end

  local items = {
    { Background = { Color = bar_bg } },
    { Foreground = { Color = bar_fg } },
    { Attribute = { Intensity = 'Normal' } },
    { Text = '|' },
  }

  if tab.is_active then
    table.insert(items, { Background = { Color = active_bg } })
  end

  table.insert(items, { Text = string.rep(' ', pad) })

  if tab.is_active then
    table.insert(items, { Attribute = { Intensity = 'Bold' } })
  end

  table.insert(items, { Text = number })

  if tab.is_active then
    table.insert(items, { Attribute = { Intensity = 'Normal' } })
  end

  table.insert(items, { Text = string.rep(' ', pad) })

  return items
end)

return config

