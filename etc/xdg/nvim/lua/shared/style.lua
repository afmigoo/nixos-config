vim.opt.termguicolors = true

-- Transparent background. Uses :highlight rather than nvim_set_hl because
-- nvim_set_hl replaces the whole group (dropping fg), :highlight only sets bg.
local function transparent()
  vim.cmd.highlight('Normal guibg=NONE ctermbg=NONE')
  vim.cmd.highlight('NormalFloat guibg=NONE ctermbg=NONE')
end

transparent()

-- Re-apply if a colorscheme is loaded later
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('shared_style', { clear = true }),
  callback = transparent,
})
