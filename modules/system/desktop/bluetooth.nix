{ ... }:

{
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # Tray icon, which Sway doesn't start by itself
  systemd.user.services.blueman-applet = {
    wantedBy = [ "sway-session.target" ];
    partOf = [ "sway-session.target" ];
    after = [ "sway-session.target" ];
  };
}
