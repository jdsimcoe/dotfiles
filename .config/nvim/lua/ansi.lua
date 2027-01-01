-- The terminal's own colors for Neovim: its default text and background plus
-- the 16 ANSI slots, and no hex. Changing the Ghostty / Rex theme recolors
-- Neovim at once.
--
-- The groups and their roles come from lua/vercel, and the base16 syntax roles
-- from lua/atelier_cave. This file only maps each role to a slot.
--
-- No slot is a subtle surface in both dark and light themes (slot 0 is a gray
-- in Merino Dark and near-black in Merino Light), so nothing is filled with
-- one: selections are reversed, and other surfaces keep the background.

local M = {}

local BG, FG = "bg", "fg" -- the terminal's defaults
local NONE = "none" -- a surface with no slot
local REVERSE = "reverse"

M.colors = {
  bg = BG,
  fg = FG,
  selection = REVERSE,
  surface = NONE,
  surface2 = NONE,
  border = 8,
  secondary = 7,
  quiet = 8,
  red = 1,
  green = 2,
  yellow = 3,
  blue = 4,
  purple = 5,
  cyan = 6,
  bright_red = 9,
  bright_green = 10,
  bright_yellow = 11,
  bright_blue = 12,
  bright_purple = 13,
  bright_cyan = 14,
  bright_white = 15,
  -- ANSI has no orange; magenta is the brighter purple
  orange = 11,
  magenta = 13,
  -- a tint has no slot either
  tint = function()
    return NONE
  end,
}

--- A lua/vercel highlight spec in cterm colors.
local function cterm(spec)
  if spec.link then
    return spec
  end
  local attrs, out = {}, {}
  for key, value in pairs(spec) do
    if key ~= "fg" and key ~= "bg" and key ~= "sp" then
      attrs[key] = value
    end
  end

  local fg, bg = spec.fg, spec.bg
  if fg == NONE then
    fg = 8 -- separators and guides drawn in a surface color
  end
  if bg == REVERSE then
    attrs.reverse = true
  elseif fg == BG and bg then
    -- background-colored text on an accent: reversing it stays readable in
    -- dark and light themes
    attrs.reverse = true
    out.ctermfg = type(bg) == "number" and bg or nil
  else
    out.ctermfg = type(fg) == "number" and fg or nil
    out.ctermbg = type(bg) == "number" and bg or nil
  end
  -- cterm has no underline color, so color the text
  if type(spec.sp) == "number" then
    out.ctermfg = out.ctermfg or spec.sp
  end

  out.cterm = attrs
  return out
end

-- Groups that only had a fill to tell them apart.
local overrides = {
  LspReferenceText = { cterm = { underline = true } },
  LspReferenceRead = { cterm = { underline = true } },
  LspReferenceWrite = { cterm = { underline = true, bold = true } },
  DiffAdd = { ctermfg = 2 },
  DiffDelete = { ctermfg = 1 },
  DiffChange = { ctermfg = 4 },
  DiffText = { ctermfg = 4, cterm = { reverse = true } },
  FlashMatch = { cterm = { underline = true, bold = true } },
  NeogitHunkHeaderHighlight = { cterm = { bold = true } },
  PmenuThumb = { ctermbg = 8 },
  SnacksPickerListCursorLine = { cterm = { reverse = true } },
}

function M.load()
  if vim.g.colors_name then
    vim.cmd("hi clear")
  end
  vim.o.termguicolors = false
  vim.g.colors_name = "ansi"

  local c = M.colors
  local groups = require("vercel").highlights(c)
  groups = vim.tbl_extend("force", groups, require("atelier_cave").palettes.syntax(c))
  for group, spec in pairs(groups) do
    vim.api.nvim_set_hl(0, group, overrides[group] or cterm(spec))
  end

  -- :terminal passes the 16 slots through
  for i = 0, 15 do
    vim.g["terminal_color_" .. i] = nil
  end
end

return M
