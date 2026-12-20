local group = vim.api.nvim_create_augroup('shared_config', { clear = true })

-- Briefly highlight yanked text (vim.hl is the 0.11+ name, vim.highlight before)
vim.api.nvim_create_autocmd('TextYankPost', {
  group = group,
  callback = function()
    (vim.hl or vim.highlight).on_yank()
  end,
})

-- Reload buffers changed on disk ('autoread' is on by default). Polls every
-- second, so edits made from another tmux pane (e.g. by Claude) show up even
-- while nvim never loses or gains focus; also checks on focus/buffer switch.
local function checktime()
  if vim.fn.getcmdwintype() == '' and vim.fn.mode() ~= 'c' then
    vim.cmd('silent! checktime')
  end
end
vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'TermLeave' }, {
  group = group,
  callback = checktime,
})
vim.uv.new_timer():start(1000, 1000, vim.schedule_wrap(checktime))
