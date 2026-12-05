return {
  {
    'nvim-telescope/telescope.nvim',
    version = '*',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-tree/nvim-web-devicons',
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
    },
    config = function()
      require('telescope').setup {
        extensions = {
          fzf = {}
        }
      }

      require('telescope').load_extension('fzf')

      local builtin = require('telescope.builtin')
      vim.keymap.set('n', "<leader>sh", builtin.help_tags, { desc = 'Telescope help tags' })
      vim.keymap.set('n', "<leader>sf", builtin.find_files, { desc = 'Telescope find files' })
      vim.keymap.set('n', "<leader>sb", builtin.buffers, { desc = 'Telescope buffers' })
      vim.keymap.set('n', "<leader>sn", function()
        builtin.find_files {
          cwd = vim.fn.stdpath("config")
        }
      end, { desc = 'Telescope find files (nvim config)' })
      vim.keymap.set('n', "<leader>sk", builtin.keymaps, { desc = 'Telescope keymaps' })

      require "config.telescope.multigrep".setup()
    end
  }
}
