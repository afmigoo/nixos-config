-- Tree view of ansible-playbook logs: PLAY > TASK > host results.
-- Opens as the main window when a log is loaded (see M.auto_open); the plain log comes up in a
-- pane below on p / <CR>. From the log: <leader>o or :AnsibleTree. ? in the tree lists the keys.
-- Follows a live log while the cursor is on the last row (G to follow, move up to stop).
-- Tree keys: <CR> jump, p peek, l/h expand/collapse, za/zM/zR folds, R refresh, q back to the log.
-- Filter: f cycles presets, F/C/I/O/S toggle failed/changed/ignored/ok/skipped, a = all;
-- or :AnsibleTreeFilter failed,skipped (from the log or the tree).

local M = {}

local ns = vim.api.nvim_create_namespace('ansiblelog_tree')

-- Worst first: a task or play shows the worst status of anything under it.
-- skipped < ok < ignored < changed < failed: ignore_errors is often deliberate (probes),
-- so it ranks under changed and doesn't hide real changes in the parents' colour.
local ORDER = { 'failed', 'changed', 'ignored', 'ok', 'skipped' }
local RANK = {}
for i, s in ipairs(ORDER) do RANK[s] = i end
local STYLE = {
  failed  = { icon = '✗', hl = 'ansFatal' },
  ignored = { icon = '!', hl = 'ansIgnoring' },
  changed = { icon = '~', hl = 'ansChanged' },
  ok      = { icon = '✓', hl = 'ansOk' },
  skipped = { icon = '↷', hl = 'ansSkipping' },
  none    = { icon = '·', hl = 'Comment' },
}
local WORD = { fatal = 'failed', failed = 'failed', changed = 'changed', ok = 'ok', skipping = 'skipped' }

-- A filter is a set of statuses. Shown: a host whose status is in the set, a task with any
-- shown host (a task without hosts, e.g. a recap line: by its own status), a play with any
-- shown task. Rows keep their real colour and counts. All five selected = show everything.
local PRESETS = { -- cycled by `f`
  { name = 'all',            sel = { failed = true, changed = true, ignored = true, ok = true, skipped = true } },
  { name = 'changed+failed', sel = { failed = true, changed = true, ignored = true } },
  { name = 'failed',         sel = { failed = true, ignored = true } },
}
local TOGGLE_KEYS = { F = 'failed', C = 'changed', I = 'ignored', O = 'ok', S = 'skipped' }

local function copy(sel)
  local t = {}
  for k, v in pairs(sel) do t[k] = v end
  return t
end

local function sel_key(sel)
  local t = {}
  for _, s in ipairs(ORDER) do if sel[s] then t[#t + 1] = s end end
  return table.concat(t, ',')
end

local function is_all(sel) return sel_key(sel) == sel_key(PRESETS[1].sel) end

local function sel_name(sel)
  for _, p in ipairs(PRESETS) do
    if sel_key(p.sel) == sel_key(sel) then return p.name end
  end
  return sel_key(sel) == '' and 'none' or 'custom'
end

local function strip_prefix(line)
  return (line:gsub('^%d%d%d%d%-%d%d%-%d%d [^|]*| ', ''))
end

local function worst(a, b)
  if not a then return b end
  if not b then return a end
  return RANK[a] <= RANK[b] and a or b
end

-- Parse the log into { plays = { {name, lnum, status, counts, tasks = { {name, lnum, status, counts, hosts} } } } }
local function parse(buf)
  local plays, play, task = {}, nil, nil
  local function new_play(name, lnum)
    play = { kind = 'play', name = name, lnum = lnum, counts = {}, tasks = {} }
    table.insert(plays, play)
    task = nil
  end
  local function add_result(node, status)
    node.counts[status] = (node.counts[status] or 0) + 1
    node.status = worst(node.status, status)
  end

  for i, raw in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
    local line = strip_prefix(raw)
    -- only header lines carry "****": stripping stars from every line (long JSON) was the slow part
    local c1 = line:byte(1)
    local header = (c1 == 80 or c1 == 84 or c1 == 82) -- P, T, R
      and line:gsub('%s*%*+%s*$', '') or ''
    local name
    if header == 'PLAY RECAP' then
      new_play('PLAY RECAP', i)
      play.recap = true
    elseif header:match('^PLAY %[') then
      new_play(header:match('^PLAY %[(.*)%]$') or header, i)
    elseif header:match('^TASK %[') or header:match('^RUNNING HANDLER %[') then
      if not play then new_play('(no play)', i) end
      name = header:match('^TASK %[(.*)%]$') or ('handler: ' .. (header:match('^RUNNING HANDLER %[(.*)%]$') or header))
      task = { kind = 'task', name = name, lnum = i, counts = {}, hosts = {} }
      table.insert(play.tasks, task)
    elseif play and play.recap then
      -- "localhost : ok=3 changed=1 unreachable=0 failed=0 ..."
      local host, rest = line:match('^(%S+)%s+:%s+(ok=.*)$')
      if host then
        local n = function(k) return tonumber(rest:match(k .. '=(%d+)')) or 0 end
        local st = (n('failed') + n('unreachable') > 0) and 'failed'
          or (n('changed') > 0 and 'changed') or 'ok'
        local t = { kind = 'task', name = host .. '  ' .. vim.trim((rest:gsub('%s+', ' '))), lnum = i, counts = {}, hosts = {}, status = st }
        table.insert(play.tasks, t)
        play.status = worst(play.status, st)
      end
    elseif task then
      local word, host, rest = line:match('^(%a+): %[(.-)%](.*)$')
      local status = word and WORD[word]
      if status then
        local item = rest:match('%(item=(.-)%)')
        if item and #item > 40 then item = item:sub(1, 39) .. '…' end
        table.insert(task.hosts, { kind = 'host', name = host .. (item and ('  ' .. item) or ''), lnum = i, status = status })
        add_result(task, status)
        add_result(play, status)
      elseif line:match('^%.%.%.ignoring') and task.hosts[#task.hosts] then
        -- previous fatal was ignore_errors: re-count it as ignored
        local h = task.hosts[#task.hosts]
        if h.status == 'failed' then
          h.status = 'ignored'
          for _, node in ipairs({ task, play }) do
            node.counts.failed = node.counts.failed - 1
            if node.counts.failed == 0 then node.counts.failed = nil end
            node.counts.ignored = (node.counts.ignored or 0) + 1
            node.status = nil
            for _, s in ipairs(ORDER) do
              if node.counts[s] then node.status = s; break end
            end
          end
        end
      end
    end
  end
  return plays
end

local function counts_text(counts)
  local parts = {}
  for _, s in ipairs(ORDER) do
    if counts[s] then table.insert(parts, s .. ':' .. counts[s]) end
  end
  return table.concat(parts, ' ')
end

-- Flatten the parsed log into rows: { text, depth, lnum, hls = { {col_s, col_e, group} } }
local function build_rows(plays, sel)
  local all = is_all(sel)
  local rows = {}
  local function row(depth, node, extra)
    local st = STYLE[node.status or 'none']
    local indent = string.rep('  ', depth)
    local icon = st.icon
    local text = indent .. icon .. ' ' .. node.name
    local hls = {
      { #indent, #indent + #icon, st.hl },
      { #indent + #icon + 1, #text, depth == 0 and 'ansPlay' or (depth == 1 and node.kind == 'task' and 'ansTask') or st.hl },
    }
    if extra and extra ~= '' then
      local s = #text + 2
      text = text .. '  ' .. extra
      table.insert(hls, { s, #text, 'Comment' })
    end
    table.insert(rows, { text = text, depth = depth, lnum = node.lnum, hls = hls })
  end

  for _, play in ipairs(plays) do
    local kept = {} -- { task, shown hosts }
    for _, t in ipairs(play.tasks) do
      local hosts = {}
      for _, h in ipairs(t.hosts) do
        if all or sel[h.status] then hosts[#hosts + 1] = h end
      end
      if all or #hosts > 0 or (#t.hosts == 0 and t.status and sel[t.status]) then
        kept[#kept + 1] = { t, hosts }
      end
    end
    if all or #kept > 0 then
      row(0, play, counts_text(play.counts))
      for _, k in ipairs(kept) do
        row(1, k[1], counts_text(k[1].counts))
        for _, h in ipairs(k[2]) do row(2, h) end
      end
    end
  end
  return rows
end

-- Fold levels from depth: play opens level 1, task opens level 2, hosts live inside the task fold.
-- Plain Lua table, not a b: variable: reading vim.b copies the whole table on every call.
local tree_depths = {} -- tree bufnr -> { [row] = depth }
_G.AnsibleTreeFold = function(lnum)
  local depths = tree_depths[vim.api.nvim_get_current_buf()] or {}
  local d = depths[lnum]
  if d == 0 then return '>1' end
  if d == 1 then return '>2' end
  return '2'
end

local function tree_win(st)
  if st.win and vim.api.nvim_win_is_valid(st.win) then return st.win end
end

local function log_win(st)
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_buf(w) == st.log then return w end
  end
end

local folds_mod = require('ansiblelog.folds')
local follow = require('ansiblelog.follow')

local function fold_starts(st)
  local starts = {}
  for i, r in ipairs(st.rows or {}) do
    if r.depth <= 1 then table.insert(starts, { row = i, level = r.depth + 1, key = r.lnum }) end
  end
  return starts
end

-- zX, not zx: zx also opens the folds around the cursor (zv), and after a filter change the
-- cursor's row number points into some other task.
local function restore_view(st, w, view, cursor_lnum, cursor_depth)
  vim.api.nvim_win_call(w, function() vim.cmd('normal! zX') end) -- new rows get the default foldlevel
  folds_mod.restore(w, fold_starts(st), st.folds)
  vim.api.nvim_win_call(w, function()
    if view then vim.fn.winrestview(view) end
    -- keep the cursor on the same node, not the same row number; if the filter hides it,
    -- on the nearest row above it at the same level or higher (a hidden task -> previous task)
    local best
    for i, r in ipairs(st.rows) do
      if r.lnum > cursor_lnum then break end
      if r.lnum == cursor_lnum or r.depth <= cursor_depth then best = i end
    end
    if best then vim.api.nvim_win_set_cursor(w, { best, 0 }) end
  end)
end

local function same_rows(a, b)
  if not a or #a ~= #b then return false end
  for i = 1, #a do
    if a[i].text ~= b[i].text or a[i].lnum ~= b[i].lnum then return false end
  end
  return true
end

-- Top bar: selected statuses in their colour, the rest dimmed, e.g.  ✗F ~C !I ✓O ↷S
local function winbar(st)
  local parts = { ' %#ansTask#filter: ' .. sel_name(st.sel) .. '%*  ' }
  for _, s in ipairs(ORDER) do
    local letter = s:sub(1, 1):upper()
    local hl = st.sel[s] and STYLE[s].hl or 'NonText'
    parts[#parts + 1] = '%#' .. hl .. '#' .. STYLE[s].icon .. letter .. '%* '
  end
  parts[#parts + 1] = '%=%#Comment#? help %*'
  return table.concat(parts)
end

local function render(st)
  local key = sel_key(st.sel)
  local w = tree_win(st)
  local rows = build_rows(parse(st.log), st.sel)
  -- live log: most reloads add output inside the current task, so the tree is unchanged
  if w and key == st.rendered_key and same_rows(st.rows, rows) then return end
  local view, cursor_lnum, cursor_depth
  local at_end = w and st.rows and follow.at_end(w) -- on the last row: keep following new rows
  if w and st.rows then
    -- open/closed state per PLAY/TASK (keyed by log line), kept across filter changes too,
    -- so a node hidden by one filter comes back as it was
    st.folds = st.folds or {}
    for k, v in pairs(folds_mod.save(w, fold_starts(st))) do st.folds[k] = v end
    if key == st.rendered_key then view = vim.api.nvim_win_call(w, vim.fn.winsaveview) end
    local cur = st.rows[vim.api.nvim_win_get_cursor(w)[1]]
    cursor_lnum, cursor_depth = cur and cur.lnum, cur and cur.depth
  end
  st.rows = rows
  st.rendered_key = key
  local lines, depths = {}, {}
  for i, r in ipairs(st.rows) do lines[i] = r.text; depths[i] = r.depth end
  if #lines == 0 then lines = { '(nothing matches the filter)' } end

  local b = st.buf
  vim.bo[b].modifiable = true
  vim.api.nvim_buf_set_lines(b, 0, -1, false, lines)
  vim.bo[b].modifiable = false
  tree_depths[b] = depths
  vim.api.nvim_buf_clear_namespace(b, ns, 0, -1)
  for i, r in ipairs(st.rows) do
    for _, h in ipairs(r.hls) do
      vim.api.nvim_buf_set_extmark(b, ns, i - 1, h[1], { end_col = h[2], hl_group = h[3] })
    end
  end
  if w then
    if cursor_lnum then
      restore_view(st, w, view, cursor_lnum, cursor_depth)
    else
      vim.api.nvim_win_call(w, function() vim.cmd('normal! zX') end)
    end
    if at_end then follow.to_end(w) end
    vim.wo[w].winbar = winbar(st)
  end
end

-- Row in the tree that contains log line `lnum` (last row starting at or before it).
local function row_for(st, lnum)
  local lo, hi, best = 1, #st.rows, nil
  while lo <= hi do
    local mid = math.floor((lo + hi) / 2)
    if st.rows[mid].lnum <= lnum then best = mid; lo = mid + 1 else hi = mid - 1 end
  end
  return best
end

-- Window options of the log's own window, given back to a log pane the tree opens: a split
-- copies the tree window's options (no numbers, nowrap, its winbar...).
local LOG_WO = { 'number', 'relativenumber', 'wrap', 'signcolumn', 'cursorline', 'winbar', 'winfixwidth', 'winfixheight' }

local function show_log_in(st, w)
  vim.api.nvim_win_set_buf(w, st.log)
  for o, v in pairs(st.log_wo or {}) do vim.wo[w][0][o] = v end
  require('ansiblelog.logwin').setup(w, st.log) -- folds etc.: a new window gets no FileType
end

-- The log pane below the tree, opened on demand by p / <CR>.
local function open_log_pane(st)
  local h = math.max(5, math.floor(vim.api.nvim_win_get_height(st.win) * 0.4))
  local w = vim.api.nvim_open_win(st.log, false, { split = 'below', win = st.win, height = h })
  show_log_in(st, w)
  return w
end

local function jump(st, stay)
  local r = st.rows[vim.api.nvim_win_get_cursor(0)[1]]
  if not r then return end
  local w = log_win(st) or open_log_pane(st)
  vim.api.nvim_win_set_cursor(w, { r.lnum, 0 })
  vim.api.nvim_win_call(w, function() vim.cmd('normal! zvzz') end)
  if not stay then vim.api.nvim_set_current_win(w) end
end

-- q: close the tree; if the log isn't shown anywhere, show it in the tree's window instead,
-- at the tree's position (or following the end if the tree was).
local function close_tree(st)
  local w = tree_win(st)
  if not w then return end
  if log_win(st) then
    vim.api.nvim_win_close(w, false)
    return
  end
  local at_end = follow.at_end(w)
  local r = st.rows[vim.api.nvim_win_get_cursor(w)[1]]
  st.win = nil
  show_log_in(st, w)
  if at_end or not r then
    follow.to_end(w)
  else
    vim.api.nvim_win_set_cursor(w, { r.lnum, 0 })
    vim.cmd('normal! zvzz')
  end
end

local function show_help(st)
  local lines, key_rows = { ' Ansible log tree', '' }, {}
  for _, k in ipairs(st.keys) do
    lines[#lines + 1] = ('  %-6s %s'):format(k[1], k[2])
    key_rows[#lines] = true
  end
  vim.list_extend(lines, {
    '',
    '  Follow  on the last row, the tree and the log pane follow a',
    '          live log: G to follow, move up to stop',
    '  Folds   za toggle, zM close all, zR open all',
    '  Log     <leader>o in the log pane: back to the tree',
    '  Filter  :AnsibleTreeFilter failed,changed  (or: all)',
    '  Plain log on open: vim.g.ansiblelog_auto_tree = false',
  })
  local width = 0
  for _, l in ipairs(lines) do width = math.max(width, vim.fn.strdisplaywidth(l)) end
  width = width + 2
  local b = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(b, 0, -1, false, lines)
  vim.bo[b].modifiable, vim.bo[b].bufhidden = false, 'wipe'
  vim.api.nvim_buf_set_extmark(b, ns, 0, 0, { end_col = #lines[1], hl_group = 'ansPlay' })
  for i, l in ipairs(lines) do
    local col = key_rows[i] and 8 or (l:match('^  %u%l+ ') and 9)
    if col then vim.api.nvim_buf_set_extmark(b, ns, i - 1, 2, { end_col = col, hl_group = 'Special' }) end
  end
  local w = vim.api.nvim_open_win(b, true, {
    relative = 'editor', style = 'minimal', border = 'rounded', title = ' ? ', title_pos = 'center',
    width = width, height = #lines,
    row = math.floor((vim.o.lines - #lines) / 2) - 1, col = math.floor((vim.o.columns - width) / 2),
  })
  vim.wo[w].foldenable = false -- the float inherits the tree window's foldexpr
  local function close() if vim.api.nvim_win_is_valid(w) then vim.api.nvim_win_close(w, true) end end
  for _, k in ipairs({ 'q', '?', '<Esc>' }) do vim.keymap.set('n', k, close, { buffer = b, nowait = true }) end
  vim.api.nvim_create_autocmd('WinLeave', { buffer = b, once = true, callback = close })
end

local state = {} -- log bufnr -> { log, buf, win, rows, filter }

-- :checktime (lua/shared/autocmds.lua runs it every second) only checks buffers shown in a window.
-- While the tree is open and its log is hidden behind it, check the log here.
local function watch(st)
  if st.timer then return end
  st.timer = vim.uv.new_timer()
  st.timer:start(1000, 1000, vim.schedule_wrap(function()
    if not st.timer then return end
    if not (tree_win(st) and vim.api.nvim_buf_is_valid(st.log)) then
      st.timer:stop(); st.timer:close(); st.timer = nil
      return
    end
    if #vim.fn.win_findbuf(st.log) == 0 and vim.fn.getcmdwintype() == '' and vim.fn.mode() ~= 'c' then
      vim.cmd('silent! checktime ' .. st.log)
    end
  end))
end

-- opts.replace: the tree takes over the log's window (the log comes back below it on p / <CR>);
-- otherwise the tree opens above the log.
function M.open(logbuf, opts)
  opts = opts or {}
  logbuf = logbuf or vim.api.nvim_get_current_buf()
  local st = state[logbuf]
  if st and tree_win(st) then
    vim.api.nvim_set_current_win(st.win)
    return
  end
  st = st or { log = logbuf, sel = copy(PRESETS[1].sel), preset = 1 }
  state[logbuf] = st

  if not (st.buf and vim.api.nvim_buf_is_valid(st.buf)) then
    st.buf = vim.api.nvim_create_buf(false, true)
    vim.bo[st.buf].filetype = 'ansiblelogtree'
    vim.bo[st.buf].bufhidden = 'hide'
    pcall(vim.api.nvim_buf_set_name, st.buf, 'ansible-tree://' .. vim.api.nvim_buf_get_name(logbuf))

    st.keys = {} -- for the help window, in this order
    local function map(lhs, fn, desc)
      vim.keymap.set('n', lhs, fn, { buffer = st.buf, nowait = true, desc = desc })
      st.keys[#st.keys + 1] = { lhs, desc }
    end
    map('<CR>', function() jump(st, false) end, 'Jump to the log line (opens the log pane)')
    map('p', function() jump(st, true) end, 'Show the log line, stay in the tree')
    map('l', 'zo', 'Expand')
    map('h', 'zc', 'Collapse')
    map('f', function()
      st.preset = (st.preset or 0) % #PRESETS + 1
      st.sel = copy(PRESETS[st.preset].sel)
      render(st)
    end, 'Cycle filter presets: all / changed+failed / failed')
    for _, key in ipairs({ 'F', 'C', 'I', 'O', 'S' }) do
      local status = TOGGLE_KEYS[key]
      map(key, function()
        st.sel[status] = not st.sel[status] or nil
        st.preset = nil
        render(st)
      end, 'Toggle ' .. status .. ' in the filter')
    end
    map('a', function()
      st.sel, st.preset = copy(PRESETS[1].sel), 1
      render(st)
    end, 'Filter: show all')
    vim.api.nvim_buf_create_user_command(st.buf, 'AnsibleTreeFilter', function(o)
      M.filter_command(logbuf, o.args)
    end, { nargs = '?', complete = M.complete_filter, desc = 'Set tree filter: failed,changed,ignored,ok,skipped | all' })
    map('R', function() render(st) end, 'Re-parse the log')
    map('q', function() close_tree(st) end, 'Close the tree (back to the plain log)')
    map('?', function() show_help(st) end, 'This help')
  end

  local logwin = vim.api.nvim_get_current_win()
  if vim.api.nvim_win_get_buf(logwin) == logbuf then
    st.log_wo = {}
    for _, o in ipairs(LOG_WO) do st.log_wo[o] = vim.wo[logwin][o] end
  end
  if opts.replace then
    vim.cmd('aboveleft split')
  else
    vim.cmd(('aboveleft %dsplit'):format(math.max(5, math.floor(vim.api.nvim_win_get_height(logwin) * 0.6))))
  end
  st.win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(st.win, st.buf)
  local wo = vim.wo[st.win][0] -- setlocal: another buffer later shown here keeps normal options
  wo.number, wo.relativenumber, wo.signcolumn = false, false, 'no'
  wo.wrap, wo.cursorline, wo.winfixwidth = false, true, false
  wo.foldmethod, wo.foldexpr = 'expr', 'v:lua.AnsibleTreeFold(v:lnum)'
  wo.foldtext = ''          -- closed fold shows the row itself, with its colours
  wo.foldlevel = 1          -- plays open, tasks collapsed (l / zo shows hosts)
  wo.foldcolumn = '1'
  wo.fillchars = 'fold: '
  render(st)

  -- Keep the tree in step with the log: follow the cursor, re-parse on reload/edit.
  if not st.au then
    st.au = vim.api.nvim_create_augroup('ansiblelog_tree_' .. logbuf, { clear = true })
    vim.api.nvim_create_autocmd('CursorMoved', {
      group = st.au, buffer = logbuf,
      callback = function()
        local w = tree_win(st)
        if not w then return end
        local r = row_for(st, vim.api.nvim_win_get_cursor(0)[1])
        if r then vim.api.nvim_win_set_cursor(w, { r, 0 }) end
      end,
    })
    vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost' }, {
      group = st.au, buffer = logbuf,
      callback = function() if tree_win(st) then render(st) end end,
    })
    vim.api.nvim_create_autocmd('BufWipeout', {
      group = st.au, buffer = logbuf,
      callback = function()
        if st.buf then tree_depths[st.buf] = nil end
        if st.buf and vim.api.nvim_buf_is_valid(st.buf) then vim.api.nvim_buf_delete(st.buf, { force = true }) end
        state[logbuf] = nil
      end,
    })
  end

  -- start with the tree cursor on the log cursor's position (the last row if the log follows)
  if follow.at_end(logwin) then
    follow.to_end(st.win)
  else
    local r = row_for(st, vim.api.nvim_win_get_cursor(logwin)[1])
    if r then vim.api.nvim_win_set_cursor(st.win, { r, 0 }) end
  end
  if opts.replace then vim.api.nvim_win_close(logwin, false) end
  watch(st)
end

-- Called once when a log is first loaded (ftplugin): open it at its last line, so a live log
-- is followed, and with the tree as the main window. Only in a normal window on a real file:
-- not previews (Telescope), floats or diffs.
function M.auto_open(buf)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  local win = vim.api.nvim_get_current_win()
  if vim.api.nvim_win_get_buf(win) ~= buf or vim.bo[buf].buftype ~= ''
    or vim.api.nvim_win_get_config(win).relative ~= '' or vim.wo[win].diff
    or vim.fn.filereadable(vim.api.nvim_buf_get_name(buf)) == 0 then
    return
  end
  -- unless something already placed the cursor (nvim +N file)
  if vim.api.nvim_win_get_cursor(win)[1] == 1 then follow.to_end(win) end
  if vim.g.ansiblelog_auto_tree ~= false then M.open(buf, { replace = true }) end
end

-- :AnsibleTreeFilter [failed,changed,...|all]: statuses by name or first letter,
-- separated by commas or spaces. No argument: show the current filter.
function M.filter_command(logbuf, args)
  args = vim.trim(args or '')
  local st = state[logbuf]
  if args == '' then
    local sel = st and st.sel or PRESETS[1].sel
    vim.notify('ansible tree filter: ' .. sel_name(sel) .. ' (' .. sel_key(sel) .. ')')
    return
  end
  local sel = {}
  for word in args:lower():gmatch('[^,%s]+') do
    if word == 'all' then
      sel = copy(PRESETS[1].sel)
    else
      local found
      for _, s in ipairs(ORDER) do
        if s == word or s:sub(1, #word) == word then found = s; break end
      end
      if not found then
        vim.notify('AnsibleTreeFilter: unknown status "' .. word .. '" (failed, changed, ignored, ok, skipped, all)', vim.log.levels.ERROR)
        return
      end
      sel[found] = true
    end
  end
  if not (st and tree_win(st)) then
    M.open(logbuf)
    st = state[logbuf]
  end
  st.sel, st.preset = sel, nil
  render(st)
end

-- Completion for comma-separated lists: complete the part after the last comma.
function M.complete_filter(arglead)
  local head, last = arglead:match('^(.*,)([^,]*)$')
  head, last = head or '', last or arglead
  local out = {}
  for _, s in ipairs({ 'failed', 'changed', 'ignored', 'ok', 'skipped', 'all' }) do
    if s:sub(1, #last) == last then out[#out + 1] = head .. s end
  end
  return out
end

function M.toggle(logbuf)
  logbuf = logbuf or vim.api.nvim_get_current_buf()
  local st = state[logbuf]
  local w = st and tree_win(st)
  if w then vim.api.nvim_win_close(w, false) else M.open(logbuf) end
end

return M
