require('markview').setup({
  preview = {
    enable = false,     -- buffers attach but start unrendered; toggle with <leader>m
    icon_provider = '', -- no icon plugin installed; use "internal" for markview's built-in icons
    map_gx = false,     -- replaced by the gx mapping below
  },
})

-- gx follows links, including TOC anchors like [Intro](#intro).
-- Markview's own gx fails while rendering is off, because the inline-markdown
-- tree isn't parsed yet; parse it fully first, then let markview open the link.
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = function(ev)
    vim.keymap.set('n', 'gx', function()
      vim.treesitter.get_parser(ev.buf):parse(true)
      vim.cmd('Markview open')
    end, { buffer = ev.buf, desc = 'Follow markdown link / anchor' })
  end,
})
