-- ansible-playbook output logs. Runs again on every reload of a live log (FileType).
-- Folds: PLAY = level 1, TASK/HANDLER = level 2 (lua/ansiblelog/logwin.lua).
-- Keys: za toggle, zc/zo close/open, zM close all, zR open all, zj/zk next/prev fold.
-- A log opens at its last line (G follows a live log, see lua/ansiblelog/follow.lua) and with
-- its tree as the main window; set vim.g.ansiblelog_auto_tree = false to get the plain log.

-- Optional log_path prefix: "2026-11-17 10:00:00,123 p=123 u=me n=ansible | "
-- (newer ansible-core adds a level: "... n=ansible INFO| ")
local buf = vim.api.nvim_get_current_buf()
require('ansiblelog.logwin').setup(vim.api.nvim_get_current_win(), buf)

-- Live logs: checktime reloads the file every second; keep folds the user opened/closed
require('ansiblelog.folds').track_log(buf)

-- First load only (b: variables survive reloads): jump to the end, open the tree.
if not vim.b[buf].ansiblelog_opened then
  vim.b[buf].ansiblelog_opened = true
  -- scheduled: :edit sets the cursor and finishes the window after FileType
  vim.schedule(function() require('ansiblelog.tree').auto_open(buf) end)
end

-- Tree (lua/ansiblelog/tree.lua): PLAY > TASK > host results
vim.keymap.set('n', '<leader>o', function() require('ansiblelog.tree').toggle() end,
  { buffer = true, desc = 'Toggle ansible log tree' })
vim.api.nvim_buf_create_user_command(0, 'AnsibleTree', function() require('ansiblelog.tree').toggle() end,
  { desc = 'Toggle ansible log tree' })
vim.api.nvim_buf_create_user_command(0, 'AnsibleTreeFilter', function(o)
  require('ansiblelog.tree').filter_command(buf, o.args)
end, {
  nargs = '?',
  complete = function(a) return require('ansiblelog.tree').complete_filter(a) end,
  desc = 'Set tree filter: failed,changed,ignored,ok,skipped | all (opens the tree)',
})

vim.b.undo_ftplugin = 'setl foldmethod< foldtext< foldlevel< foldcolumn< fillchars< conceallevel< concealcursor< autoread<'
  .. ' | silent! nunmap <buffer> <leader>o | silent! delcommand -buffer AnsibleTree | silent! delcommand -buffer AnsibleTreeFilter'
