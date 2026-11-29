local palette_path = vim.fn.expand("~/.config/fox-themes/generated/nvim-colors.lua")
local chunk = loadfile(palette_path)
local ok, p = pcall(function()
  return chunk and chunk() or {}
end)
if not ok or type(p) ~= "table" then
  p = {}
end

local function apply_palette(colors)
  if not p.background then
    return
  end

  colors.bg = p.background
  colors.bg_dark = p.dark_background
  colors.bg_dark1 = p.darker_background
  colors.bg_float = p.dark_background
  colors.bg_statusline = p.dark_background
  colors.bg_sidebar = p.dark_background
  colors.bg_highlight = p.lighter_background
  colors.bg_visual = p.selection

  colors.fg = p.foreground
  colors.fg_dark = p.dark_foreground
  colors.fg_gutter = p.muted
  colors.comment = p.muted_fg
  colors.border = p.accent

  colors.red = p.bright_red or p.red
  colors.orange = p.orange
  colors.yellow = p.bright_yellow or p.yellow
  colors.green = p.bright_green or p.green
  colors.cyan = p.bright_cyan or p.cyan
  colors.blue = p.bright_blue or p.blue
  colors.magenta = p.bright_magenta or p.magenta
  colors.purple = p.bright_magenta or p.magenta
  colors.teal = p.cyan

  colors.error = p.bright_red
  colors.warning = p.bright_yellow
  colors.info = p.bright_cyan
  colors.hint = p.bright_green
end

local function apply_highlights(hl, colors)
  hl.Visual = { bg = p.selection or colors.bg_visual, fg = p.selection_fg or colors.fg }

  hl.NormalFloat = { bg = colors.bg_float, fg = colors.fg }
  hl.FloatBorder = { bg = colors.bg_float, fg = colors.border }
  hl.FloatTitle = { bg = colors.bg_float, fg = p.primary or colors.orange, bold = true }
  hl.Pmenu = { bg = colors.bg_float, fg = colors.fg }
  hl.PmenuSel = { bg = p.selection or colors.bg_visual, fg = p.selection_fg or colors.fg, bold = true }

  hl.LineNr = { fg = p.muted_fg or colors.fg_dark }
  hl.CursorLineNr = { fg = p.primary or colors.orange, bold = true }

  hl.SnacksPickerBorder = { fg = colors.border, bg = colors.bg_float }
  hl.SnacksPickerTitle = { fg = p.primary or colors.orange, bold = true }
  hl.SnacksNotifierInfo = { fg = colors.info }
  hl.SnacksNotifierWarn = { fg = colors.warning }
  hl.SnacksNotifierError = { fg = colors.error }
  hl.SnacksDashboardHeader = { fg = p.primary or colors.orange, bold = true }
  hl.SnacksDashboardIcon = { fg = p.accent or colors.cyan }
  hl.SnacksDashboardKey = { fg = p.accent or colors.cyan, bold = true }
  hl.SnacksDashboardDesc = { fg = colors.fg }
end

if vim.g.colors_name then
  vim.cmd("hi clear")
end
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end

vim.g.colors_name = "dynamic-fox"

local has_tn, tokyonight = pcall(require, "tokyonight")
if has_tn then
  local opts = {
    transparent = true,
    on_colors = apply_palette,
    on_highlights = apply_highlights,
  }
  tokyonight.setup(opts)
  require("tokyonight.theme").setup(require("tokyonight.config").extend(opts))
  vim.g.colors_name = "dynamic-fox"
end
