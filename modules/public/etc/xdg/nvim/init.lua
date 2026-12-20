-- Shared config for every user, installed to /etc/xdg/nvim.
-- Plugins come from Nix (modules/public/system/programs/neovim.nix).
-- Lua modules live under lua/shared/ so a user's own lua/ can't shadow them.

require('shared.options')
require('shared.style')
require('shared.autocmds')

-- One file per plugin in lua/shared/plugins/
for _, name in ipairs({
  'oil',
  'cmp',
  'nvim-tree',
  'gitsigns',
  'telescope',
  'diffview',
  'markview',
  'ansiblelogtree',
}) do
  local ok, err = pcall(require, 'shared.plugins.' .. name)
  if not ok then
    vim.notify('Failed to load shared.plugins.' .. name .. ':\n' .. err, vim.log.levels.WARN)
  end
end

-- Loaded last so it can reference any plugin
require('shared.keymaps')

-- Personal config, if any, loads after and can override everything above
local personal = vim.fn.stdpath('config')
if vim.uv.fs_stat(personal .. '/init.lua') then
  dofile(personal .. '/init.lua')
elseif vim.uv.fs_stat(personal .. '/init.vim') then
  vim.cmd.source(personal .. '/init.vim')
end
