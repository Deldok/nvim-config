return {
  "stevearc/aerial.nvim",
  event = "User AstroFile",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons",
  },
  opts = {
    -- Position links
    layout = {
      default_direction = "left",
      placement = "edge",
      min_width = 30,
      max_width = 40,
    },
    -- NICHT automatisch öffnen
    open_automatic = false,  -- <<< WICHTIG: Auf false gesetzt
    
    -- Icons für Python-Elemente
    icons = {
      Class = "󰠱 ",
      Function = "󰊕 ",
      Method = " ",
      Constructor = " ",
      Variable = "󰀫 ",
      Module = " ",
      Constant = "󰏿 ",
    },
    -- Filtere unwichtige Elemente
    filter_kind = {
      python = {
        "Class",
        "Function",
        "Method",
        "Constructor",
      },
    },
    -- Highlight beim Navigieren
    highlight_on_hover = true,
    highlight_on_jump = 300,
    -- Keybindings im Aerial-Window
    keymaps = {
      ["<CR>"] = "actions.jump",
      ["o"] = "actions.jump",
      ["<C-v>"] = "actions.jump_vsplit",
      ["<C-s>"] = "actions.jump_split",
      ["p"] = "actions.scroll",
      ["q"] = "actions.close",
      ["{"] = "actions.prev",
      ["}"] = "actions.next",
      ["[["] = "actions.prev_up",
      ["]]"] = "actions.next_up",
    },
    -- Treesitter Backend
    backends = { "treesitter", "lsp", "markdown", "man" },
    -- Anzeige
    show_guides = true,
    guides = {
      mid_item = "├─",
      last_item = "└─",
      nested_top = "│ ",
      whitespace = "  ",
    },
  },
}
