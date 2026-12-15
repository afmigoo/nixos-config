{ pkgs, ... }:

{
  networking.hostName = "nixos";
  networking.networkmanager = {
    enable = true;
    # OpenVPN connections. Import one:
    #   nmcli connection import type openvpn file my.ovpn
    plugins = [ pkgs.networkmanager-openvpn ];
  };

  # Firmware blobs for WiFi cards (Intel iwlwifi, Realtek, ...).
  # Also covers other devices (sound, GPU); loaded only if the device exists.
  hardware.enableRedistributableFirmware = true;
}
