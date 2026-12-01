require("config.lazy")

vim.keymap.set("n", "<space><space>x", "<cmd>source %<CR>", { desc = "Source file" })
vim.keymap.set("n", "<space>x", ":.lua<CR>", { desc = "Source line (lua)" })
vim.keymap.set("v", "<space>x", ":lua<CR>", { desc = "Source selection (lua)" })
vim.keymap.set("t", "<C-q>", [[<C-\><C-n>]], { desc = "Exit terminal input" })

-- small terminal at the bottom
local job_id = 0
vim.keymap.set("n", "<space>st", function()
  vim.cmd("botright 15split | terminal")
  job_id = vim.bo.channel
  vim.cmd.startinsert()
end, { desc = "Open small terminal window at the bottom" })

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
