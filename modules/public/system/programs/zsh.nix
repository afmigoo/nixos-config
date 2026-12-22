{ lib, pkgs, ... }:

# zsh set up to feel like fish, while staying bash-compatible.
{
  programs.zsh = {
    enable = true;
    histSize = 50000;
    # Skip the first-run wizard shown to users without a ~/.zshrc.
    shellInit = "zsh-newuser-install() { :; }";
    syntaxHighlighting = {
      enable = true;
      styles = {
        arg0 = "fg=blue";
        suffix-alias = "fg=blue,underline";
        autodirectory = "fg=blue,underline";
      };
    };
    # Grey suggestion while typing; Right accepts it, Ctrl+Right one word.
    autosuggestions = {
      enable = true;
      strategy = [ "history" "completion" ];
    };

    # Like fish's default prompt, on two lines:
    #   user@host:~/dev/some/code/repo-name(main)
    #   >
    promptInit = ''
      autoload -Uz vcs_info add-zsh-hook
      zstyle ':vcs_info:*' enable git
      zstyle ':vcs_info:git:*' formats '(%b)'
      zstyle ':vcs_info:git:*' actionformats '(%b|%a)'

      _prompt_precmd() {
        vcs_info
        # Escape % so odd branch names print as-is.
        PROMPT="''${IN_NIX_SHELL:+%F{yellow\}[nix:''${name:-shell}]%f }"
        PROMPT+="%F{blue}%n%f@%m:%~''${vcs_info_msg_0_//\%/%%}"
        PROMPT+=$'\n%(?..%F{red}[%?]%f)%(!.#.>) '
      }
      add-zsh-hook precmd _prompt_precmd
    '';

    interactiveShellInit = lib.mkMerge [
      # fzf: keep only Ctrl+R. Must be set before fzf loads.
      (lib.mkBefore ''
        FZF_CTRL_T_COMMAND=""
        FZF_ALT_C_COMMAND=""
      '')
      ''
        # Bare zsh binds almost no special keys; map the usual ones.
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
        bindkey '^[[3;5~' kill-word           # Ctrl+Delete

        # Tab menu: highlighted selection, arrow keys, Shift+Tab goes back.
        zmodload zsh/complist
        zstyle ':completion:*' menu select
        bindkey '^[[Z' reverse-menu-complete
        bindkey -M menuselect '^[[Z' reverse-menu-complete
        # Lowercase also matches uppercase, then match anywhere in the name.
        zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}' 'l:|=* r:|=*'
        # File colors as in ls. Read late: LS_COLORS is set after this.
        zstyle -e ':completion:*' list-colors 'reply=(''${(s.:.)LS_COLORS})'
        # Group matches under headings.
        zstyle ':completion:*' group-name ""
        zstyle ':completion:*:descriptions' format '%F{yellow}%d%f'

        setopt HIST_IGNORE_ALL_DUPS # keep only the newest copy of a command
        setopt HIST_IGNORE_SPACE    # a leading space keeps it out of history
        WORDCHARS=""                # word keys stop at / - . like in fish
      ''
      # Up/Down search history for the typed text.
      # Must load after syntax highlighting, which uses mkAfter (1500).
      (lib.mkOrder 1600 ''
        source ${pkgs.zsh-history-substring-search}/share/zsh-history-substring-search/zsh-history-substring-search.zsh
        bindkey '^[[A' history-substring-search-up
        bindkey '^[OA' history-substring-search-up
        bindkey '^[[B' history-substring-search-down
        bindkey '^[OB' history-substring-search-down
      '')
    ];
  };

  # Ctrl+R: history list with search.
  programs.fzf.keybindings = true;

  users.defaultUserShell = pkgs.zsh;
  # Root keeps plain bash, so it still works if the zsh setup breaks.
  users.users.root.shell = pkgs.bashInteractive;
}
