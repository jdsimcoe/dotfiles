return {
  -- Atom and Flexoki stay available as :colorscheme atom / flexoki-dark, but
  -- only load when picked.
  { "jdsimcoe/atom-nvim", lazy = true },
  { "kepano/flexoki-neovim", name = "flexoki", lazy = true },

  -- ansi (colors/ansi.lua, lua/ansi.lua) uses the terminal's own 16 colors, so
  -- it follows whatever theme Ghostty or Rex has. The fixed palettes are still
  -- available as :colorscheme atelier-cave / vercel, which follow 'background'.
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "ansi",
    },
  },

  -- The ansi colorscheme has no fill for menus, so outline them.
  {
    "saghen/blink.cmp",
    opts = {
      completion = {
        menu = { border = "rounded" },
        documentation = { window = { border = "rounded" } },
      },
    },
  },

  -- Statusline in the Starship prompt's style: no blocks or separators,
  -- ▼ in normal mode and ▲ in insert, the directory in bold purple, the
  -- branch in secondary gray.
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      -- lualine reads only gui colors from highlight groups; the ansi
      -- colorscheme has only cterm ones.
      local utils = require("lualine.utils.utils")
      local extract = utils.extract_highlight_colors
      utils.extract_highlight_colors = function(group, scope)
        if vim.g.colors_name ~= "ansi" then
          return extract(group, scope)
        end
        local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
        if vim.tbl_isempty(hl) then
          return extract(group, scope)
        end
        local color = vim.tbl_extend("force", hl.cterm or {}, { fg = hl.ctermfg, bg = hl.ctermbg })
        if scope then
          return color[scope]
        end
        return color
      end

      local markers = {
        n = "▼",
        i = "▲",
        v = "▲ VISUAL",
        V = "▲ V-LINE",
        ["\22"] = "▲ V-BLOCK",
        R = "▲ REPLACE",
        c = "▼",
        t = "▲",
      }
      opts.options.theme = "vercel"
      opts.options.section_separators = ""
      opts.options.component_separators = ""
      opts.sections.lualine_a = {
        function()
          local m = vim.api.nvim_get_mode().mode
          return markers[m] or markers[m:sub(1, 1)] or m
        end,
      }
      opts.sections.lualine_b = { { "branch", icon = "" } }
      -- the last lualine_c entry is LazyVim's file path; modified files go amber
      opts.sections.lualine_c[#opts.sections.lualine_c] = {
        LazyVim.lualine.pretty_path({ directory_hl = "Directory", filename_hl = "Bold", modified_hl = "WarningMsg" }),
      }
      opts.sections.lualine_y = { "progress" }
      opts.sections.lualine_z = { "location" }
    end,
  },
}
