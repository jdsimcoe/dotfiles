-- lualine theme for the ansi, vercel and atelier-cave colorschemes: no background
-- blocks, like the Starship prompt. Everything sits on the editor background.
-- Colors come from whichever of them is loaded (lualine reloads this file
-- on every ColorScheme).
local c = require("vercel").colors(vim.o.background)
if vim.g.colors_name == "ansi" then
  c = setmetatable({ bg = "None", fg = "None" }, { __index = require("ansi").colors })
end

local section = { fg = c.secondary, bg = c.bg }
local mode = function(fg)
  return { a = { fg = fg, bg = c.bg, gui = "bold" }, b = section, c = section }
end

return {
  normal = mode(c.fg),
  insert = mode(c.fg),
  visual = mode(c.purple),
  replace = mode(c.red),
  command = mode(c.fg),
  terminal = mode(c.fg),
  inactive = {
    a = { fg = c.quiet, bg = c.bg },
    b = { fg = c.quiet, bg = c.bg },
    c = { fg = c.quiet, bg = c.bg },
  },
}
