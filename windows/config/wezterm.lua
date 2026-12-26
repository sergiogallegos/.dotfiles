local wezterm = require("wezterm")

return {
  -- Default Shell and Launch Menu
  default_prog = { "pwsh.exe" },
  launch_menu = {
    { label = "PowerShell (Default)", args = { "pwsh.exe" } },
    { label = "Command Prompt", args = { "cmd.exe" } },
    { label = "WSL", args = { "wsl.exe" } },
  },

  default_cwd = wezterm.home_dir,

  -- Font Configuration
  font = wezterm.font_with_fallback({
    {family="Fira Code"},
    {family="Consolas"},
    {family="Cascadia Code"},
    {family="Courier New"},
  }),
  font_size = 14.0,

  -- Disable italic styles globally
  font_rules = {
    {
      italic = true,
      font = wezterm.font("Fira Code", {italic=false}),
    },
  },

  -- Window Appearance
  window_background_opacity = 1.0,
  inactive_pane_hsb = { saturation = 0.5, brightness = 0.5 },
  adjust_window_size_when_changing_font_size = false,
  window_decorations = "TITLE | RESIZE",
  window_padding = {
    left = 15,
    right = 15,
    top = 15,
    bottom = 15,
  },

  -- Tab Bar Configuration
  enable_tab_bar = true,
  show_tab_index_in_tab_bar = true,
  tab_bar_at_bottom = true,
  hide_tab_bar_if_only_one_tab = false,
  use_fancy_tab_bar = false,
  tab_max_width = 15,

  -- Scrolling Configuration
  scrollback_lines = 5000,

  -- Color Scheme
  colors = {
    foreground = "#C0C0C0",
    background = "#111111",
    cursor_bg = "#FFAA00",
    cursor_fg = "#000000",
    cursor_border = "#FFAA00",
    selection_bg = "#44475a",
    selection_fg = "#ffffff",
    ansi = {
      "#1C1C1C", "#F43753", "#73D7A7", "#FFA724",
      "#95E6CB", "#F07178", "#5B97C1", "#C0C0C0",
    },
    brights = {
      "#4D4D4D", "#F43753", "#73D7A7", "#FFA724",
      "#95E6CB", "#F07178", "#5B97C1", "#E5E5E5",
    },
    tab_bar = {
      background = "#2C2C2C",
      active_tab = {
        bg_color = "#111111",
        fg_color = "#ECEFF4",
      },
      inactive_tab = {
        bg_color = "#2C2C2C",
        fg_color = "#B0B0B0",
      },
      new_tab = {
        bg_color = "#2C2C2C",
        fg_color = "#B0B0B0",
      },
    },
  },

  -- Key Bindings
  keys = {
    { key = "t", mods = "CTRL|SHIFT", action = wezterm.action.SpawnTab("DefaultDomain") },
    { key = "w", mods = "CTRL|SHIFT", action = wezterm.action.CloseCurrentTab { confirm = true } },
    { key = "LeftArrow", mods = "CTRL|SHIFT", action = wezterm.action.ActivateTabRelative(-1) },
    { key = "RightArrow", mods = "CTRL|SHIFT", action = wezterm.action.ActivateTabRelative(1) },
    { key = "q", mods = "CTRL|SHIFT", action = wezterm.action.QuitApplication, },
  },
}
