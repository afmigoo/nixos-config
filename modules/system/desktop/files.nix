{ lib, ... }:

# Shared desktop config files, copied from the repo etc/ into /etc.
# Every user gets the same files.
{
  environment.etc = {
    "sway/config".source = ../../../etc/sway/config;

    # Listed one by one: NixOS adds its own sway/config.d/nixos.conf.
    "sway/config.d/application_defaults".source = ../../../etc/sway/config.d/application_defaults;
    "sway/config.d/autostart_applications".source = ../../../etc/sway/config.d/autostart_applications;
    "sway/config.d/default".source = ../../../etc/sway/config.d/default;
    "sway/config.d/input".source = ../../../etc/sway/config.d/input;
    "sway/config.d/output".source = ../../../etc/sway/config.d/output;
    "sway/config.d/theme".source = ../../../etc/sway/config.d/theme;

    "sway/scripts".source = ../../../etc/sway/scripts;

    "xdg/waybar".source = ../../../etc/xdg/waybar;
    "xdg/foot/foot.ini".source = ../../../etc/xdg/foot/foot.ini;
    "mako/config".source = ../../../etc/mako/config;
  }
  # Wallpapers for rotating-bg.sh, only if the folder exists in the repo.
  // lib.optionalAttrs (builtins.pathExists ../../../etc/backgrounds) {
    "backgrounds".source = ../../../etc/backgrounds;
  };
}
