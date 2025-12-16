return {
  "rebelot/heirline.nvim",
  optional = true,
  event = "BufEnter",

  opts = function(_, opts)
    local ok, status = pcall(require, "astroui.status")
    if not ok then return opts end

    local env = require("plugins.python.env")

    ----------------------------------------------------------------------
    -- Python-Badge nur bei Python-Dateien
    ----------------------------------------------------------------------
    local python_env_component = {
      condition = function()
        return vim.bo.filetype == "python"
      end,
      provider = function()
        return " " .. env.get_badge() .. " "
      end,
      hl = { fg = "green", bold = true },
      update = { "BufEnter", "DirChanged" },
    }

    ----------------------------------------------------------------------
    -- Wir hängen das Python-Badge rechts neben file_info an
    ----------------------------------------------------------------------
    table.insert(opts.statusline, 4, python_env_component)

    return opts
  end,
}
