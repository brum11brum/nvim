return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    cmd = "Neotree",
    keys = {
      {
        "<localleader>",
        "<cmd>Neotree reveal<cr>",
        desc = "Neo-tree reveal",
      },
    },
    opts = {
      filesystem = {
        window = {
          mappings = {
            ["<localleader>"] = "close_window",
          },
        },
      },
    },
  },
}
