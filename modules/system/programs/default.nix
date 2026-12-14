{ pkgs, ... }:

# Installed for every user. Programs with real config get their own file.
{
  imports = [
    ./firefox.nix
    ./neovim.nix
    ./zsh.nix
  ];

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
