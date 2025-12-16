return {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    "stevearc/dressing.nvim",     -- schöne UI · VS Code Style
    "nvim-lua/plenary.nvim",
    "folke/noice.nvim",           -- für command routing
    "nvim-telescope/telescope-ui-select.nvim",
  },

  config = function()
    ----------------------------------------------------------------------
    -- TELESCOPE SETUP
    ----------------------------------------------------------------------
    local telescope = require("telescope")
    local actions = require("telescope.actions")

    telescope.setup({
      defaults = {
        prompt_prefix = "   ",
        selection_caret = " ",
        sorting_strategy = "ascending",
        layout_strategy = "vertical",

        layout_config = {
          height = 0.85,
          width = 0.80,
          prompt_position = "top",
        },

        border = true,

        mappings = {
          i = {
            ["<C-j>"] = actions.move_selection_next,
            ["<C-k>"] = actions.move_selection_previous,
            ["<C-c>"] = actions.close,
          },
        },
      },

      pickers = {
        commands = {
          theme = "dropdown",
          previewer = false,
          layout_config = { width = 70, height = 20 },
        },
      },

      extensions = {
        ["ui-select"] = {
          require("telescope.themes").get_dropdown({}),
        },
      },
    })

    telescope.load_extension("ui-select")

    ----------------------------------------------------------------------
    -- VS CODE STYLE COMMAND CENTER DEFINIEREN
    ----------------------------------------------------------------------
    local command_center = {}

    -- kleine Helper-Funktion
    local function add(desc, cmd, icon)
      table.insert(command_center, {
        name = icon .. "  " .. desc,
        value = cmd,
      })
    end

    ----------------------------------------------------------------------
    -- SYSTEM-KOMMANDOS
    ----------------------------------------------------------------------
    add("Open Command Palette", ":Telescope commands", "")
    add("Open File Browser", ":Telescope find_files", "")
    add("Search in Files", ":Telescope live_grep", "")
    add("Recent Files", ":Telescope oldfiles", "")
    add("Buffers", ":Telescope buffers", "")
    add("Help Tags", ":Telescope help_tags", "")

    ----------------------------------------------------------------------
    -- LSP / CODE ACTIONS
    ----------------------------------------------------------------------
    add("LSP: Code Action", ":lua vim.lsp.buf.code_action()", "")
    add("LSP: Rename", ":lua vim.lsp.buf.rename()", "")
    add("LSP: Jump to Definition", ":lua vim.lsp.buf.definition()", "󰘧")
    add("LSP: Find References", ":Telescope lsp_references", "󰌹")
    add("LSP: Symbols", ":Telescope lsp_document_symbols", "󰆐")

    ----------------------------------------------------------------------
    -- TREESITTER
    ----------------------------------------------------------------------
    add("TreeSitter: Highlight Groups", ":Telescope treesitter", "")

    ----------------------------------------------------------------------
    -- NOICE COMMAND CENTER
    ----------------------------------------------------------------------
    add("Noice: History", ":Noice history", "")
    add("Noice: Messages", ":Noice messages", "󰍪")
    add("Noice: Last Message", ":Noice last", "")

    ----------------------------------------------------------------------
    -- GIT
    ----------------------------------------------------------------------
    add("Git Status", ":Telescope git_status", "")
    add("Git Branches", ":Telescope git_branches", "")
    add("Git Commits", ":Telescope git_commits", "")

    ----------------------------------------------------------------------
    -- PYTHON EXTRAS (für dich)
    ----------------------------------------------------------------------
    add("Python Runner", ":lua require('plugins.python.core').run()", "")
    add("Python Debug", ":lua require('plugins.python.core').debug()", "")

    ----------------------------------------------------------------------
    -- COMMAND CENTER PICKER
    ----------------------------------------------------------------------
    local function open_command_center()
      require("telescope.pickers")
        .new({}, {
          prompt_title = "  Command Center",
          finder = require("telescope.finders").new_table({
            results = command_center,
            entry_maker = function(entry)
              return {
                value = entry.value,
                display = entry.name,
                ordinal = entry.name,
              }
            end,
          }),
          sorter = require("telescope.config").values.generic_sorter({}),
          attach_mappings = function(_, map)
            map("i", "<CR>", function(prompt_bufnr)
              local entry = require("telescope.actions.state").get_selected_entry()
              require("telescope.actions").close(prompt_bufnr)
              vim.cmd(entry.value)
            end)
            return true
          end,
        })
        :find()
    end

    ----------------------------------------------------------------------
    -- KEYMAPS
    ----------------------------------------------------------------------
    vim.keymap.set("n", "<leader>p", open_command_center, { desc = " Command Center" })

  end,
}
