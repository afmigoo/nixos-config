{ lib, pkgs, ... }:

let
  # `--config` forces the shared /etc/sway/config,
  # so a user's own ~/.config/sway/config is ignored.
  swayCommand = "sway --config /etc/sway/config";

  session = name: command: pkgs.writeTextDir "${name}.desktop" ''
    [Desktop Entry]
    Name=${name}
    Exec=${command}
    Type=Application
  '';

  # F3 menu on the login screen. Bash is a rescue option.
  sessions = pkgs.symlinkJoin {
    name = "login-sessions";
    paths = [
      (session "Sway" swayCommand)
      (session "Bash" "${pkgs.bashInteractive}/bin/bash --login")
    ];
  };
in
{
  # greetd login manager. Starts sway unless another session is picked.
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = lib.concatStringsSep " " [
        "${pkgs.tuigreet}/bin/tuigreet"
        "--time"
        "--remember"
        "--greeting 'Penrose 512'"
        "--sessions ${sessions}"
        "--cmd '${swayCommand}'"
      ];
      user = "greeter";
    };
  };

  # Screen locker (also sets up PAM so it can check passwords)
  programs.gtklock.enable = true;
}
