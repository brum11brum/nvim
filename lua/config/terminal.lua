-- One mini terminal (bottom 15-line split). Normal-mode <leader>t* from any buffer.
local M = {}

local MINI_MARK = "mini_terminal"

local function mini_terminal_buf()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "terminal" and vim.b[buf][MINI_MARK] then
      return buf
    end
  end
  return nil
end

local function win_for_buf(buf)
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_buf(win) == buf then
      return win
    end
  end
  return nil
end

local function start_or_focus()
  local buf = mini_terminal_buf()
  if not buf then
    vim.cmd("botright 15split | terminal")
    buf = vim.api.nvim_get_current_buf()
    vim.b[buf][MINI_MARK] = true
    vim.bo[buf].bufhidden = "hide"
    vim.cmd.startinsert()
    return
  end
  local win = win_for_buf(buf)
  if win then
    vim.api.nvim_set_current_win(win)
    vim.cmd.startinsert()
    return
  end
  vim.cmd("botright 15split")
  vim.api.nvim_win_set_buf(vim.api.nvim_get_current_win(), buf)
  vim.cmd.startinsert()
end

local function hide_mini()
  local buf = mini_terminal_buf()
  if not buf then return end
  local win = win_for_buf(buf)
  if not win then return end
  if vim.api.nvim_get_current_win() == win then
    vim.cmd.close()
  else
    vim.api.nvim_win_close(win, true)
  end
end

local function kill_mini()
  local buf = mini_terminal_buf()
  if not buf then return end
  local win = win_for_buf(buf)
  if win then vim.api.nvim_win_close(win, true) end
  if vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_delete(buf, { force = true })
  end
end

function M.setup()
  vim.keymap.set("n", "<leader>ts", start_or_focus, { desc = "Terminal: start or focus" })
  vim.keymap.set("n", "<leader>th", hide_mini, { desc = "Terminal: hide (keep job)" })
  vim.keymap.set("n", "<leader>tq", kill_mini, { desc = "Terminal: kill" })
end

return M
