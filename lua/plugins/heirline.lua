return {
  "rebelot/heirline.nvim",
  opts = function(_, opts)
    local status = require("astroui.status")
    local env = require("plugins.python.env")

    ----------------------------------------------------------------------
    -- 1. CUSTOM MODE COMPONENT (N, I, V, R, C)
    ----------------------------------------------------------------------
    local mode_colors = {
      n = "blue",       -- Normal
      i = "green",      -- Insert
      v = "purple",     -- Visual
      V = "purple",     -- Visual Line
      ["\22"] = "purple", -- Visual Block (Ctrl-V)
      R = "red",        -- Replace
      c = "yellow",     -- Command
      t = "cyan",       -- Terminal
    }

    local mode_text = {
      n = "N",
      no = "N",
      nov = "N",
      noV = "N",
      ["n\22"] = "N",
      i = "I",
      ic = "I",
      ix = "I",
      v = "V",
      vs = "V",
      V = "V",
      Vs = "V",
      ["\22"] = "V",
      ["\22s"] = "V",
      R = "R",
      Rc = "R",
      Rv = "R",
      Rx = "R",
      c = "C",
      cv = "C",
      ce = "C",
      r = "R",
      rm = "R",
      ["r?"] = "R",
      ["!"] = "!",
      t = "T",
    }

    local custom_mode = status.component.builder({
      {
        provider = function()
          local mode = vim.fn.mode()
          return " " .. (mode_text[mode] or mode:upper()) .. " "
        end,
        hl = function()
          local mode = vim.fn.mode()
          return {
            fg = "bg",  -- Weißer Text
            bg = mode_colors[mode] or "fg",  -- Farbiger Hintergrund
            bold = true,
          }
        end,
        update = {
          "ModeChanged",
          pattern = "*:*",
          callback = vim.schedule_wrap(function()
            vim.cmd("redrawstatus")
          end),
        },
      },
    })

    ----------------------------------------------------------------------
    -- 2. PYTHON BADGE
    ----------------------------------------------------------------------
    local python_badge = status.component.builder({
      {
        condition = function() 
          return vim.bo.filetype == "python" 
        end,
        provider = function() 
          return "  " .. env.get_badge() .. " " 
        end,
        hl = { fg = "#7FB4CA", bold = true },
      },
    })

    ----------------------------------------------------------------------
    -- 3. STATUSLINE NEU
    ----------------------------------------------------------------------
    opts.statusline = {
      hl = { fg = "fg", bg = "bg" },
      
      custom_mode,                       -- 1. UNSER Mode (N/I/V)
      status.component.git_branch(),     -- 2. Git Branch
      status.component.file_info(),      -- 3. Filename
      python_badge,                      -- 4. Python Badge
      status.component.git_diff(),       -- 5. Git Diff
      status.component.diagnostics(),    -- 6. Errors
      status.component.fill(),           -- Spacer
      status.component.cmd_info(),       -- Right side
      status.component.lsp(),
      status.component.treesitter(),
      status.component.nav(),
    }

    return opts
  end,
}
