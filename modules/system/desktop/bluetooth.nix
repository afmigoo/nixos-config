{ ... }:

# Bluetooth, with Blueman for pairing.
{
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # Blueman's tray icon. Sway doesn't start it by itself.
  # See sway.nix for why this is sway-session.target.
  systemd.user.services.blueman-applet = {
    wantedBy = [ "sway-session.target" ];
    partOf = [ "sway-session.target" ];
    after = [ "sway-session.target" ];
  };
}
