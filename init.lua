require("config.lazy")


-- Keymaps

-- execute code keymaps
vim.keymap.set("n", "<space><space>x", "<cmd>source %<CR>", { desc = "Source file" })
vim.keymap.set("n", "<space>x", ":.lua<CR>", { desc = "Source line (lua)" })
vim.keymap.set("v", "<space>x", ":lua<CR>", { desc = "Source selection (lua)" })

-- terminal keymaps
vim.keymap.set("t", "<C-q>", [[<C-\><C-n>]], { desc = "Terminal: normal mode in window" })
require("config.terminal").setup()

-- other options
vim.opt.shiftwidth = 4
vim.opt.clipboard = "unnamedplus"

-- Highlight when yanking text
-- Try it with `yap` in normal mode
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-tank', { clear = true }),
  callback = function()
    vim.hl.hl_op()
  end,
})

vim.filetype.add({
  extension = {
    marcin = 'marcin',
  },
})
