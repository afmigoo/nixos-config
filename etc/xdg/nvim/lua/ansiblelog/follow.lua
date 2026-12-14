-- "tail -f" for ansiblelog windows (the log and its tree): a window whose cursor is on the
-- last line before a reload is moved to the new last line after it; anywhere else it stays.
-- Press G to start following, move up to stop. Only used by lua/ansiblelog/*, so it never
-- touches other buffers.

local M = {}

-- Cursor on the last line, or on a closed fold that ends there (folds keep the cursor on
-- their first line).
function M.at_end(win)
  return vim.api.nvim_win_call(win, function()
    local last, l = vim.fn.line('$'), vim.fn.line('.')
    return l == last or vim.fn.foldclosedend(l) == last
  end)
end

function M.to_end(win)
  vim.api.nvim_win_call(win, function() vim.cmd('normal! G') end)
end

return M
