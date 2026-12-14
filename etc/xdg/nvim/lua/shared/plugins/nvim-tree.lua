require('nvim-tree').setup({
  view = {
    width = { max = '90%' }, -- fit the longest visible name, capped at 90% of the screen
    float = {
      enable = true,
      quit_on_focus_loss = true,
    },
  },
  actions = {
    open_file = { quit_on_open = true },
  },
})
