-- Keep the user's open/closed folds across a rebuild (live log reloaded every second by checktime).
-- `starts` lists the fold-start lines of a window: { { row = n, level = 1|2, key = stable id } }.
-- key must survive the rebuild: the log line number of the PLAY/TASK (logs only grow).

local M = {}
local follow = require('ansiblelog.follow')

function M.save(win, starts)
  local saved = {}
  vim.api.nvim_win_call(win, function()
    for _, s in ipairs(starts) do
      local c = vim.fn.foldclosed(s.row)
      -- inside a closed parent the state can't be read: leave it to the default
      if c == s.row then saved[s.key] = 'close'
      elseif c == -1 then saved[s.key] = 'open' end
    end
  end)
  return saved
end

function M.restore(win, starts, saved)
  vim.api.nvim_win_call(win, function()
    local parent_closed = false
    for _, s in ipairs(starts) do
      if s.level == 1 or not parent_closed then
        local want, closed = saved[s.key], vim.fn.foldclosed(s.row) == s.row
        -- only act on a real difference: :foldclose on a closed fold closes its parent
        if want == 'close' and not closed then
          vim.cmd(('silent! %dfoldclose'):format(s.row))
        elseif want == 'open' and closed then
          vim.cmd(('silent! %dfoldopen'):format(s.row))
        end
      end
      if s.level == 1 then parent_closed = vim.fn.foldclosed(s.row) == s.row end
    end
  end)
end

-- One pass over a log buffer per change (cached on changedtick): the list of fold starts.
-- Header = PLAY [ / PLAY RECAP / TASK [ / RUNNING HANDLER [ at line start or after "| "
-- (log_path prefix: "... n=ansible | " or "... n=ansible INFO| ").
local scans = {} -- bufnr -> { tick, starts }

local function header_at(line, word)
  local p = line:find(word, 1, true)
  return p and (p == 1 or line:sub(p - 2, p - 1) == '| ')
end

function M.scan(buf)
  local tick = vim.api.nvim_buf_get_changedtick(buf)
  local c = scans[buf]
  if c and c.tick == tick then return c end
  local starts = {}
  for i, l in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
    if header_at(l, 'PLAY [') or header_at(l, 'PLAY RECAP') then
      starts[#starts + 1] = { row = i, level = 1, key = i }
    elseif header_at(l, 'TASK [') or header_at(l, 'RUNNING HANDLER [') then
      starts[#starts + 1] = { row = i, level = 2, key = i }
    end
  end
  c = { tick = tick, starts = starts }
  scans[buf] = c
  return c
end

local function log_starts(buf) return M.scan(buf).starts end

-- Create the log's folds in `win` as manual folds: PLAY = level 1, TASK/HANDLER = level 2.
-- ~5ms on a 20k-line log, against ~60ms for a foldexpr that Vim calls once per line.
-- Manual folds don't follow the text, so this runs again on every (re)load.
function M.build(win, buf)
  local starts = M.scan(buf).starts
  local n = vim.api.nvim_buf_line_count(buf)
  vim.api.nvim_win_call(win, function()
    vim.wo[win][0].foldmethod = 'manual'
    vim.cmd('silent! normal! zE')
    -- a fold ends where the next fold of the same or a higher level starts
    local ends = {}
    local open = {} -- level -> index of the fold still open at that level
    for i, s in ipairs(starts) do
      for lvl = s.level, 2 do
        if open[lvl] then ends[open[lvl]] = s.row - 1; open[lvl] = nil end
      end
      open[s.level] = i
    end
    for _, i in pairs(open) do ends[i] = n end
    -- inner (task) folds first, then plays around them: an Ex range touching a closed
    -- fold is stretched to the whole fold, so a task created inside a play would grab all of it
    for lvl = 2, 1, -1 do
      for i, s in ipairs(starts) do
        if s.level == lvl and ends[i] > s.row then
          vim.cmd(('silent! %d,%dfold'):format(s.row, ends[i]))
        end
      end
    end
    vim.cmd('silent! normal! zx') -- apply 'foldlevel': plays open, tasks closed
  end)
end

vim.api.nvim_create_autocmd('BufWipeout', {
  group = vim.api.nvim_create_augroup('ansiblelog_scans', { clear = true }),
  callback = function(a) scans[a.buf] = nil end,
})

-- Log buffers: save before checktime reloads the file, restore once the ftplugin has re-run.
-- A window that was on the last line moves to the new last line (lua/ansiblelog/follow.lua).
local pending = {} -- bufnr -> { [win] = saved }

function M.track_log(buf)
  local group = vim.api.nvim_create_augroup('ansiblelog_folds_' .. buf, { clear = true })
  -- With 'autoread' Vim reloads silently and skips FileChangedShell, the only event that
  -- runs while the old folds still exist. Off for this buffer; the handler below reloads instead.
  vim.bo[buf].autoread = false
  -- Defining FileChangedShell replaces Vim's own handling, so we choose what happens:
  -- reload like 'autoread' would, but ask if the buffer has unsaved edits.
  vim.api.nvim_create_autocmd('FileChangedShell', {
    group = group, buffer = buf,
    callback = function()
      if vim.v.fcs_reason == 'deleted' then return end
      if vim.bo[buf].modified then
        vim.v.fcs_choice = 'ask'
        return
      end
      local per_win = {}
      for _, w in ipairs(vim.fn.win_findbuf(buf)) do
        per_win[w] = {
          folds = M.save(w, log_starts(buf)),
          follow = follow.at_end(w),
          view = vim.api.nvim_win_call(w, vim.fn.winsaveview), -- the reload loses the scroll position
        }
      end
      pending[buf] = per_win
      vim.v.fcs_choice = 'reload'
    end,
  })
  -- after FileType (which resets foldlevel); fires for checktime/autoread reloads, not :e
  vim.api.nvim_create_autocmd('FileChangedShellPost', {
    group = group, buffer = buf,
    callback = function()
      local per_win = pending[buf]
      pending[buf] = nil
      if not per_win then return end
      for w, saved in pairs(per_win) do
        if vim.api.nvim_win_is_valid(w) and vim.api.nvim_win_get_buf(w) == buf then
          M.build(w, buf)
          M.restore(w, log_starts(buf), saved.folds)
          if saved.follow then
            follow.to_end(w)
          else
            vim.api.nvim_win_call(w, function() vim.fn.winrestview(saved.view) end)
          end
        end
      end
    end,
  })
end

return M
