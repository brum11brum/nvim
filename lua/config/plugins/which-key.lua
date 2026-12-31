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
        { "<leader>s", group = "Search (Telescope)" },
        { "<leader>t", group = "Terminal" },
        { "<leader>u", group = "UI toggles" },
        { "<leader>l", group = "LSP" },
        { "<leader>lc", group = "Calls" },
        { "<leader><space>", group = "Run" },
        { "gr",        group = "LSP (gr...)" },
        { "[",         group = "Previous" },
        { "]",         group = "Next" },
      },
    },
  },
}
