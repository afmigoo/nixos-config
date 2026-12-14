{ pkgs, ... }:

# Shared config lives in ../../../etc/xdg/nvim and loads each user's
# ~/.config/nvim/init.{lua,vim} at the end. Plugins are pinned by the channel.
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    configure = {
      customLuaRC = ''
        local dir = '/etc/xdg/nvim'
        if not vim.tbl_contains(vim.opt.runtimepath:get(), dir) then
          vim.opt.runtimepath:prepend(dir)
        end
        dofile(dir .. '/init.lua')
      '';
      packages.shared.start = with pkgs.vimPlugins; [
        oil-nvim
        nvim-cmp
        cmp-path
        cmp-buffer
        nvim-tree-lua
        gitsigns-nvim
        telescope-nvim
        plenary-nvim
        diffview-nvim
        markview-nvim
      ];
    };
  };

  environment.etc."xdg/nvim".source = ../../../etc/xdg/nvim;

  # Used by telescope (grep, files) and the + clipboard register
  environment.systemPackages = with pkgs; [
    ripgrep
    fd
    wl-clipboard
  ];
}
