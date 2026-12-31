require("config.lazy")


-- Keymaps

-- execute code keymaps
vim.keymap.set("n", "<leader><space>f", "<cmd>source %<CR>", { desc = "Source file" })
vim.keymap.set("n", "<leader><space>l", ":.lua<CR>", { desc = "Source line (lua)" })
vim.keymap.set("v", "<leader><space>l", ":lua<CR>", { desc = "Source selection (lua)" })

-- terminal keymaps
vim.keymap.set("t", "<C-q>", [[<C-\><C-n>]], { desc = "Terminal: normal mode in window" })
require("config.terminal").setup()

-- Global Quickfix keymaps
vim.keymap.set("n", "<leader>q", function()
  if vim.fn.getqflist({ winid = 0 }).winid ~= 0 then -- quickfix window open?
    vim.cmd("cclose")
  elseif #vim.fn.getqflist() == 0 then
    vim.notify("Quickfix list is empty", vim.log.levels.INFO)
  else
    vim.cmd("botright copen")
  end
end, { desc = "Quickfix: toggle" })

-- other options
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.clipboard = "unnamedplus"
vim.opt.updatetime = 250
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.scrolloff = 8
vim.opt.splitright = true
vim.opt.splitbelow = true

-- undo and excluding sensitive files from it
vim.opt.undofile = true
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
  group = vim.api.nvim_create_augroup("user-sensitive", { clear = true }),
  pattern = { "*.env", ".env.*", "*secret*", "*credential*", "/dev/shm/*" },
  callback = function()
    vim.opt_local.undofile = false
    vim.opt_local.swapfile = false
  end,
})

-- diagnostics appear on line with cursor
vim.diagnostic.config({ virtual_text = { current_line = true } })

-- Line legth guide; filetypes set vim.b.line_limit in after/ftplugin
vim.keymap.set("n", "<leader>uc", function()
  local wo = vim.wo[0][0] -- current window, current buffer only
  if wo.colorcolumn ~= "" then
    wo.colorcolumn = ""
  else
    wo.colorcolumn = tostring((vim.b.line_limit or 80) + 1)
  end
end, { desc = "Line length guide: toggle" })

-- Highlight when yanking text
-- Try it with `yap` in normal mode
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking text',
  group = vim.api.nvim_create_augroup('user-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.hl_op()
  end,
})

vim.treesitter.language.register("qrobot", "robot")

-- -- commented out because of claude suggestion
-- vim.api.nvim_create_autocmd("FileType", {
--   pattern = "robot",
--   callback = function(args)
--     vim.treesitter.start(args.buf, "qrobot")
--   end,
-- })

vim.filetype.add({
  extension = {
    marcin = 'marcin',
  },
})
