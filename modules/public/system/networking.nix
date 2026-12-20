{ pkgs, ... }:

{
  networking.hostName = "lenix";
  networking.networkmanager = {
    enable = true;
    plugins = [ pkgs.networkmanager-openvpn ];
  };

  # Firmware for WiFi, sound and GPU
  hardware.enableRedistributableFirmware = true;
}
