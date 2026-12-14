-- Window setup for an ansiblelog buffer: folds (PLAY = level 1, TASK/HANDLER = level 2),
-- closed-fold text and ANSI concealing. Used by the ftplugin and by the tree when it opens
-- a log pane (a new window gets no FileType event, so nothing else would set it up).
local folds = require('ansiblelog.folds')

local M = {}

-- Closed fold: header (coloured by worst result inside) + per-status counts.
-- e.g.  TASK [copy]  changed:1 ok:2  (7 lines)
-- Statuses, worst first; key = word at line start, hl = group from syntax/ansiblelog.vim
local statuses = {
  { key = 'fatal',    label = 'failed',  hl = 'ansFatal' },
  { key = 'failed',   label = 'failed',  hl = 'ansFatal' },
  { key = 'changed',  label = 'changed', hl = 'ansChanged' },
  { key = 'rescued',  label = 'rescued', hl = 'ansRescued' },
  { key = 'ok',       label = 'ok',      hl = 'ansOk' },
  { key = 'skipping', label = 'skipped', hl = 'ansSkipping' },
}
local order = { 'failed', 'changed', 'rescued', 'ok', 'skipped' }
local hl_of = {}
for _, s in ipairs(statuses) do hl_of[s.label] = s.hl end

local function strip_prefix(line)
  return (line:gsub('^%d%d%d%d%-%d%d%-%d%d [^|]*| ', ''))
end

-- Cache per buffer, dropped when the buffer changes (a live log changes every second).
local cache_of = {}

_G.AnsibleLogFoldText = function()
  local s, e = vim.v.foldstart, vim.v.foldend
  local buf = vim.api.nvim_get_current_buf()
  local tick = vim.api.nvim_buf_get_changedtick(buf)
  local cache = cache_of[buf]
  if not cache or cache.tick ~= tick then
    cache = { tick = tick }
    cache_of[buf] = cache
  end
  local key = s .. ':' .. e
  if cache[key] then return cache[key] end

  local counts = {}
  for _, l in ipairs(vim.api.nvim_buf_get_lines(buf, s, e, false)) do
    local word = strip_prefix(l):match('^(%a+): %[')
    for _, st in ipairs(statuses) do
      if word == st.key then
        counts[st.label] = (counts[st.label] or 0) + 1
        break
      end
    end
  end

  local header = strip_prefix(vim.fn.getline(s)):gsub('%s*%*+%s*$', '')
  local worst = 'Folded'
  for _, label in ipairs(order) do
    if counts[label] then worst = hl_of[label]; break end
  end

  local chunks = { { header, worst }, { '  ' } }
  for _, label in ipairs(order) do
    if counts[label] then
      table.insert(chunks, { label .. ':' .. counts[label] .. ' ', hl_of[label] })
    end
  end
  table.insert(chunks, { ' (' .. (e - s + 1) .. ' lines)', 'Comment' })
  cache[key] = chunks
  return chunks
end

vim.api.nvim_create_autocmd('BufWipeout', {
  group = vim.api.nvim_create_augroup('ansiblelog_foldtext', { clear = true }),
  callback = function(a) cache_of[a.buf] = nil end,
})

function M.setup(win, buf)
  local wo = vim.wo[win][0] -- setlocal: only this buffer in this window
  wo.foldtext = 'v:lua.AnsibleLogFoldText()'
  wo.foldlevel = 1      -- open: PLAYs visible, tasks collapsed
  wo.foldcolumn = '1'   -- gutter showing fold markers (click to toggle)
  wo.fillchars = 'fold: '
  wo.conceallevel = 2      -- hide ANSI colour codes (syntax/ansiblelog.vim colours the text)
  wo.concealcursor = 'nc'  -- also on the cursor line, except in visual/insert mode
  folds.build(win, buf)
end

return M
