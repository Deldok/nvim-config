return {
  "rebelot/kanagawa.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    require("kanagawa").setup({
      compile = false,             -- Performance (false = nicht kompilieren)
      undercurl = true,            -- Für diagnostics
      commentStyle = { italic = true },
      functionStyle = {},
      keywordStyle = { italic = false, bold = false },
      statementStyle = { bold = false },
      typeStyle = {},
      transparent = false,         -- Kein transparenter Background
      dimInactive = false,         -- Inaktive Windows nicht dimmen
      terminalColors = true,       -- Terminal Farben setzen
      
      colors = {
        theme = {
          all = {
            ui = {
              bg_gutter = "none"   -- Keine Gutter-Hintergrundfarbe
            }
          }
        }
      },
      
      overrides = function(colors)
        local theme = colors.theme
        return {
          -- Telescope
          TelescopeTitle = { fg = theme.ui.special, bold = true },
          TelescopePromptNormal = { bg = theme.ui.bg_p1 },
          TelescopePromptBorder = { fg = theme.ui.bg_p1, bg = theme.ui.bg_p1 },
          TelescopeResultsNormal = { fg = theme.ui.fg_dim, bg = theme.ui.bg_m1 },
          TelescopeResultsBorder = { fg = theme.ui.bg_m1, bg = theme.ui.bg_m1 },
          TelescopePreviewNormal = { bg = theme.ui.bg_dim },
          TelescopePreviewBorder = { bg = theme.ui.bg_dim, fg = theme.ui.bg_dim },
          
          -- Floating Windows
          NormalFloat = { bg = "none" },
          FloatBorder = { bg = "none" },
          FloatTitle = { bg = "none" },
          
          -- Completions (cmp)
          Pmenu = { fg = theme.ui.shade0, bg = theme.ui.bg_p1 },
          PmenuSel = { fg = "NONE", bg = theme.ui.bg_p2 },
          PmenuSbar = { bg = theme.ui.bg_m1 },
          PmenuThumb = { bg = theme.ui.bg_p2 },
        }
      end,
      
      theme = "dragon",  -- "wave", "dragon", "lotus"
      background = {
        dark = "dragon",
        light = "lotus"
      },
    })
  end,
}
