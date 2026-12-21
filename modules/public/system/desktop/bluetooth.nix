{ ... }:

{
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # Pairing prompts and auto-connect, which Sway doesn't start by itself
  systemd.user.services.blueman-applet = {
    wantedBy = [ "sway-session.target" ];
    partOf = [ "sway-session.target" ];
    after = [ "sway-session.target" ];
  };

  # No tray icon: waybar's bluetooth module shows the state
  programs.dconf.enable = true;
  programs.dconf.profiles.user.databases = [{
    settings."org/blueman/general".plugin-list = [ "!StatusIcon" "!ShowConnected" ];
  }];
}
