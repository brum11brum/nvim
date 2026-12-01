return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "classic",
      delay = 0,
      icons = {
        mappings = vim.g.have_nerd_font,
      },
      spec = {
        { "<leader>f", group = "Find" },
        { "<leader>x", group = "Config / debug" },
        { "gr",        group = "LSP (gr...)" },
        { "[",         group = "Previous" },
        { "]",         group = "Next" },
      },
    },
  },
}
