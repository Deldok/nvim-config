return {
  "MeanderingProgrammer/render-markdown.nvim",
  ft = { "markdown" },
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-web-devicons",
  },
  opts = {
    heading = { sign = false },
    code = { style = "full" },
    checkbox = { enabled = true },
    bullet = { enabled = true },
    link = { enabled = true },
  },
}
