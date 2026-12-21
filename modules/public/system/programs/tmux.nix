{ ... }:

{
  programs.tmux = {
    enable = true;
    extraConfig = ''
      # vi keys in copy mode and the command prompt
      set -g mode-keys vi
      set -g status-keys vi

      # prefix + h/j/k/l: move between panes
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R

      # prefix + H/J/K/L: resize panes (repeatable without re-pressing prefix)
      bind -r H resize-pane -L 5
      bind -r J resize-pane -D 5
      bind -r K resize-pane -U 5
      bind -r L resize-pane -R 5

      # copy mode: v to start selection, y to yank, C-v for rectangle
      # y (and mouse selection) also goes to the Wayland clipboard
      set -s copy-command 'wl-copy'
      bind -T copy-mode-vi v send -X begin-selection
      bind -T copy-mode-vi C-v send -X rectangle-toggle
      bind -T copy-mode-vi y send -X copy-pipe-and-cancel

      # pass focus in/out to apps (nvim uses it to reload files changed on disk)
      set -g focus-events on

      # number windows and panes from 1; renumber windows when one closes
      set -g base-index 1
      setw -g pane-base-index 1
      set -g renumber-windows on

      set -g status-style "bg=blue,fg=black"
      set -g pane-active-border-style "fg=blue"
    '';
  };
}
