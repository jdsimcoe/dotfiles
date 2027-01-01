-- Atelier Cave Dark / Atelier Cave Light for Neovim.
--
-- Bram de Haan's violet "cool-warm" Atelier palette
-- (atelierbram.github.io/syntax-highlighting/atelier-schemes/cave):
--   base00 #19171c  base01 #26232a  base02 #585260  base03 #655f6d
--   base04 #7e7887  base05 #8b8792  base06 #e2dfe7  base07 #efecf4
--   base08 #be4678 red     base09 #aa573c orange  base0A #a06e3b yellow
--   base0B #2a9292 green   base0C #398bc6 cyan    base0D #576ddb blue
--   base0E #955ae7 violet  base0F #bf40bf magenta
--
-- The 16 ANSI slots, background, foreground and selection match
-- .config/ghostty/themes/Atelier Cave {Dark,Light}.ghostty and the Rex themes
-- imported from them, so :terminal and the Starship prompt match too. The
-- editor UI and plugin highlights come from lua/vercel (same roles: violet
-- paths and accent, ANSI 7 secondary gray, yellow changed, red failed, green
-- added); syntax below follows base16's roles for the Atelier look.

local M = {}

M.palettes = {
  dark = {
    bg = "#19171C",
    fg = "#E2DFE7",
    selection = "#3E2B59",
    ansi = {
      "#26232A",
      "#BE4678",
      "#2A9292",
      "#A06E3B",
      "#576DDB",
      "#955AE7",
      "#398BC6",
      "#8B8792",
      "#655F6D",
      "#CE7399",
      "#38C2C2",
      "#C18C57",
      "#8999E6",
      "#B78FEF",
      "#69A7D3",
      "#EFECF4",
    },
    orange = "#AA573C",
    magenta = "#BF40BF",
    -- base01, between base01 and base02, base02
    surface = "#26232A",
    surface2 = "#2C2930",
    border = "#585260",
  },
  light = {
    bg = "#EFECF4",
    fg = "#26232A",
    selection = "#DBCCF1",
    ansi = {
      "#26232A",
      "#BE4678",
      "#2A9292",
      "#A06E3B",
      "#576DDB",
      "#955AE7",
      "#398BC6",
      "#585260",
      "#7E7887",
      "#93345B",
      "#1D6363",
      "#734F2B",
      "#2B45CA",
      "#7224E0",
      "#2C6A96",
      "#19171C",
    },
    orange = "#AA573C",
    magenta = "#BF40BF",
    -- base06, between base06 and base05, base05
    surface = "#E2DFE7",
    surface2 = "#D9D6DE",
    border = "#8B8792",
  },
}

-- base16 syntax roles: constants and numbers orange, types yellow, strings
-- green (teal here), functions blue, keywords violet, properties red, escapes
-- and builtins cyan, special variables magenta.
function M.palettes.syntax(c)
  return {
    -- yellow cursor, like the Ghostty / Rex themes (TermCursor links here)
    Cursor = { fg = c.bg, bg = c.yellow },

    Constant = { fg = c.orange },
    Number = { fg = c.orange },
    Boolean = { fg = c.orange },
    Character = { fg = c.red },
    Type = { fg = c.yellow },
    Structure = { fg = c.purple },
    Typedef = { fg = c.yellow },
    StorageClass = { fg = c.yellow },
    Label = { fg = c.yellow },
    Special = { fg = c.cyan },
    SpecialChar = { fg = c.magenta },
    Tag = { fg = c.red },
    Macro = { fg = c.red },

    ["@constant"] = { fg = c.orange },
    ["@constant.builtin"] = { fg = c.orange },
    ["@constant.macro"] = { fg = c.orange },
    ["@variable.builtin"] = { fg = c.magenta },
    ["@type"] = { fg = c.yellow },
    ["@type.builtin"] = { fg = c.yellow },
    ["@type.definition"] = { fg = c.yellow },
    ["@module"] = { fg = c.yellow },
    ["@label"] = { fg = c.yellow },
    ["@string.escape"] = { fg = c.cyan },
    ["@string.regexp"] = { fg = c.cyan },
    ["@string.special.symbol"] = { fg = c.magenta },
    ["@punctuation.special"] = { fg = c.magenta },
    ["@tag"] = { fg = c.red },
    ["@tag.builtin"] = { fg = c.red },
    ["@markup.heading"] = { fg = c.blue, bold = true },
    ["@markup.raw"] = { fg = c.green },
    ["@markup.link.label"] = { fg = c.cyan },
    ["@property.json"] = { fg = c.blue },
    ["@property.jsonc"] = { fg = c.blue },
    ["@property.yaml"] = { fg = c.blue },
    ["@property.toml"] = { fg = c.blue },
    ["@lsp.type.enumMember"] = { fg = c.orange },
    ["@lsp.mod.deprecated"] = { strikethrough = true },
  }
end

--- Loads Atelier Cave for `background`, or for the current 'background'.
function M.load(background)
  require("vercel").load(background, { name = "atelier-cave", palettes = M.palettes })
end

return M
