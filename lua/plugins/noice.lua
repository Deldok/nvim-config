return {
  "folke/noice.nvim",
  event = "VeryLazy",
  dependencies = {
    "MunifTanjim/nui.nvim",
    "rcarriga/nvim-notify",
  },

  opts = {
    ----------------------------------------------------------------------
    -- 1) COMMANDLINE UI
    ----------------------------------------------------------------------
    cmdline = {
      enabled = true,
      view = "cmdline_popup",
      format = {
        cmdline = { icon = "" },
        search_down = { icon = " " },
        search_up = { icon = " " },
        filter = { icon = "" },
        lua = { icon = "" },
        help = { icon = "❓" },
      },
    },

    ----------------------------------------------------------------------
    -- 2) POPUP LAYOUTS
    ----------------------------------------------------------------------
    views = {
      cmdline_popup = {
        border = { style = "rounded", padding = { 1, 2 } },
        relative = "editor",
        position = { row = "40%", col = "50%" },
        size = { min_width = 60, width = "auto", height = "auto" },
        win_options = {
          winhighlight = "Normal:Normal,FloatBorder:FloatBorder",
        },
      },

      popupmenu = {
        relative = "editor",
        border = { style = "rounded", padding = 1 },
        position = { row = "45%", col = "50%" },
        size = { width = 60, height = 10 },
      },

      split = {
        size = "30%",
        position = "bottom",
      },

      hover = {
        border = { style = "rounded" },
        position = { row = 2, col = 2 },
        size = { width = "60%", height = "auto" },
      },
    },

    ----------------------------------------------------------------------
    -- 3) ROUTES – Noise Filtering
    ----------------------------------------------------------------------
    routes = {
      {
        filter = { event = "msg_show", find = "written" },
        opts = { skip = true },
      },
      {
        filter = { event = "msg_show", find = "lines? yanked" },
        opts = { skip = true },
      },
    },

    ----------------------------------------------------------------------
    -- 4) LSP UI SETTINGS — Variante 1 (Hover & Signature NICHT Noice!)
    ----------------------------------------------------------------------
    lsp = {
      progress = { enabled = true },

      -- ❌ DEAKTIVIERT: Hover → handled by Astro/LSP
      hover = {
        enabled = false,
        silent = true,
      },

      -- ❌ DEAKTIVIERT: Signature Help → handled by Astro/LSP
      signature = {
        enabled = false,
      },

      -- LSP Messages → Noice darf das machen
      message = {
        enabled = true,
        view = "notify",
      },
    },

    ----------------------------------------------------------------------
    -- 5) NOTIFY BACKEND
    ----------------------------------------------------------------------
    notify = {
      enabled = true,
      view = "notify",
    },

    ----------------------------------------------------------------------
    -- 6) PRESETS
    ----------------------------------------------------------------------
    presets = {
      bottom_search = true,
      command_palette = true,
      long_message_to_split = true,
      inc_rename = true,
      lsp_doc_border = true,
    },
  },

  ------------------------------------------------------------------------
  -- 7) KEYMAPS
  ------------------------------------------------------------------------
  config = function(_, opts)
    require("noice").setup(opts)

    local map = vim.keymap.set

    map("n", "<leader>ch", "<cmd>Noice history<CR>", { desc = "Command History" })
    map("n", "<leader>cm", "<cmd>Noice messages<CR>", { desc = "Message Log" })
    map("n", "<leader>cl", "<cmd>Noice last<CR>", { desc = "Last message" })

    -- Hover fallback: zuerst Noice, wenn disabled → Astro Hover
    map("n", "K", function()
      if not require("noice.lsp").hover() then
        vim.lsp.buf.hover()
      end
    end, { desc = "LSP Hover" })

    -- Klassisches Vim Command-Fenster
    map("n", "<leader>cc", "q:", { desc = "Command Window" })
  end,
}
