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

  programs.zsh = {
    enable = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
    # Bare zsh binds almost no special keys; map the usual ones.
    interactiveShellInit = ''
      bindkey -e
      bindkey '^[[H'    beginning-of-line   # Home
      bindkey '^[OH'    beginning-of-line
      bindkey '^[[1~'   beginning-of-line   # Home (tmux)
      bindkey '^[[F'    end-of-line         # End
      bindkey '^[OF'    end-of-line
      bindkey '^[[4~'   end-of-line         # End (tmux)
      bindkey '^[[3~'   delete-char         # Delete
      bindkey '^[[1;5C' forward-word        # Ctrl+Right
      bindkey '^[[1;5D' backward-word       # Ctrl+Left
      bindkey '^H'      backward-kill-word  # Ctrl+Backspace
    '';
  };
  users.defaultUserShell = pkgs.zsh;

  environment.systemPackages = with pkgs; [
    htop
    nvd
    opencode
    opentofu
    sops
    yt-dlp
  ];
}
