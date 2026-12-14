{ pkgs, ... }:

{
  # greetd login manager. `--config` forces the shared /etc/sway/config,
  # so a user's own ~/.config/sway/config is ignored.
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd 'sway --config /etc/sway/config'";
      user = "greeter";
    };
  };

  # Screen locker (also sets up PAM so it can check passwords)
  programs.gtklock.enable = true;
}
