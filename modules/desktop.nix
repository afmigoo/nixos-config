{ pkgs, ... }:

{
  # Sway with its stock config (/etc/sway/config).
  # Default keys: Mod4+Return = foot terminal, Mod4+d = wmenu launcher.
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  # greetd login manager, using tuigreet to start sway
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd sway";
      user = "greeter";
    };
  };
}
