return {
  "AstroNvim/astroui",
  opts = function(_, opts)
    ----------------------------------------------------------------------
    -- COLORSCHEME
    ----------------------------------------------------------------------
    opts.colorscheme = "kanagawa-wave"
    
    ----------------------------------------------------------------------
    -- HIGHLIGHTS
    ----------------------------------------------------------------------
    opts.highlights = opts.highlights or {}
    opts.highlights.init = opts.highlights.init or {}

    -- Zeilennummern
    opts.highlights.init.LineNr = { fg = "#54546D", bold = false }
    opts.highlights.init.CursorLineNr = { fg = "#DCA561", bold = true }
    opts.highlights.init.LineNrAbove = { fg = "#727169", bold = false }
    opts.highlights.init.LineNrBelow = { fg = "#727169", bold = false }
    opts.highlights.init.CursorLine = { bg = "#223249" }
    
    -- Visual/Search
    opts.highlights.init.Visual = { bg = "#2D4F67", bold = true }
    opts.highlights.init.Search = { bg = "#2D4F67", fg = "#DCA561", bold = true }
    opts.highlights.init.IncSearch = { bg = "#E82424", fg = "#DCD7BA", bold = true }
    
    -- Diff
    opts.highlights.init.DiffAdd = { fg = "#76946A", bg = "#1F1F28" }
    opts.highlights.init.DiffDelete = { fg = "#C34043", bg = "#1F1F28" }
    opts.highlights.init.DiffChange = { fg = "#7E9CD8", bg = "#1F1F28" }
    
    -- Python Badge Highlight
    opts.highlights.init.AstroVenv = { fg = "#7FB4CA", bold = true }

    return opts
  end,
}
