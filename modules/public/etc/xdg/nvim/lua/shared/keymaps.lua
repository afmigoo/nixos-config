local map = vim.keymap.set

-- File tree
map('n', '<leader>e', '<CMD>NvimTreeToggle<CR>', { desc = 'Toggle file tree' })

-- Telescope (required lazily so a missing plugin doesn't break startup)
local function telescope(picker)
  return function() require('telescope.builtin')[picker]() end
end
map('n', '<leader>ff', telescope('find_files'), { desc = 'Telescope find files' })
map('n', '<leader>fg', telescope('live_grep'),  { desc = 'Telescope live grep' })
map('n', '<leader>fb', telescope('buffers'),    { desc = 'Telescope buffers' })
map('n', '<leader>fh', telescope('help_tags'),  { desc = 'Telescope help tags' })

-- Git (gitsigns)
map('n', '<leader>gd', function()
  if vim.wo.diff then vim.cmd('only | diffoff') else require('gitsigns').diffthis() end
end, { desc = 'Toggle diff vs HEAD (split)' })
map('n', '<leader>g-', '<CMD>Gitsigns toggle_deleted<CR>', { desc = 'Toggle removed lines inline' })

-- Git review (diffview.nvim): MR-style view of all changed files in a new tab.
-- Pressing it again inside the review closes it.
map('n', '<leader>gr', function()
  local ok, lib = pcall(require, 'diffview.lib')
  if not ok then
    vim.notify('diffview.nvim is not installed', vim.log.levels.WARN)
    return
  end
  if lib.get_current_view() then
    vim.cmd('DiffviewClose')
    return
  end
  vim.ui.input({ prompt = 'Review against: ', default = 'master...' }, function(rev)
    if rev and rev ~= '' then vim.cmd('DiffviewOpen ' .. rev) end
  end)
end, { desc = 'Git review: changed files vs revision (toggle)' })

-- Markdown preview (markview.nvim), off by default
map('n', '<leader>m', '<CMD>Markview toggle<CR>', { desc = 'Toggle markdown rendering' })
