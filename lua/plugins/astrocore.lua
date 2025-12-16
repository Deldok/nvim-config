return {
  "AstroNvim/astrocore",
  opts = {
    mappings = {
      n = {
        -- Oil
        ["<Leader>e"] = { "<cmd>Oil<CR>", desc = "Oil Explorer" },
        ["<Leader>o"] = { "<cmd>Oil --float<CR>", desc = "Oil Float" },
        
        -- Noice
        ["<Leader>sn"] = { "<cmd>Noice<CR>", desc = "Noice Messages" },
        ["<Leader>snh"] = { "<cmd>Noice history<CR>", desc = "Noice History" },
        ["<Leader>snl"] = { "<cmd>Noice last<CR>", desc = "Noice Last Message" },
        ["<Leader>snd"] = { "<cmd>Noice dismiss<CR>", desc = "Noice Dismiss All" },
        ["<Leader>sne"] = { "<cmd>Noice errors<CR>", desc = "Noice Errors" },
        
        -- Aerial (Object Browser)
        ["<Leader>0"] = { "<cmd>AerialToggle<CR>", desc = "Toggle Object Browser" },

        -- Python - Leader Bindings
        ["<leader>9"] = { desc = "Python" },
        ["<leader>9r"] = { 
          function() require("plugins.python.runner").run() end, 
          desc = "Run Python" 
        },
        ["<leader>9d"] = { 
          function() print("Debug folgt…") end, 
          desc = "Debug Python" 
        },
        ["<leader>9t"] = { 
          function() print("Test folgt…") end, 
          desc = "Test Python" 
        },
        ["<leader>9q"] = {
          function()
            pcall(vim.api.nvim_win_close, 0, true)
          end,
          desc = "Output schließen"
        },
        ["<leader>9c"] = {
          "<cmd>vert copen 25<CR>",
          desc = "QuickFix öffnen"
        },
        -- Markdown (nur mit render-markdown, OHNE Browser-Preview)
        ["<Leader>m"] = { desc = "Markdown" },
        ["<Leader>mt"] = {
          function()
            local ok, render_md = pcall(require, "render-markdown")
            if ok then
              render_md.toggle()
            else
              vim.notify("render-markdown nicht installiert!", vim.log.levels.ERROR)
            end
          end,
           desc = "Toggle Markdown Render",
        },

        ["<Leader>me"] = {
          function()
            local ok, render_md = pcall(require, "render-markdown")
            if ok then
              render_md.expand()
            else
              vim.notify("render-markdown nicht installiert!", vim.log.levels.ERROR)
            end
          end,
             desc = "Expand Markdown",
            
        },
      },
    },
  },
}
