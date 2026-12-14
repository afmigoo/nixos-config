{ pkgs, ... }:

# Installed for every user.
{
  programs.firefox = {
    enable = true;
    package = pkgs.firefox-esr;
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  programs.tmux.enable = true;
  programs.git.enable = true;

  environment.systemPackages = with pkgs; [
    htop
    nvd
    opencode
    opentofu
    sops
    yt-dlp
  ];
}
