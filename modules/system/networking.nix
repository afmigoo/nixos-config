{ ... }:

{
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Firmware blobs for WiFi cards (Intel iwlwifi, Realtek, ...).
  # Also covers other devices (sound, GPU); loaded only if the device exists.
  hardware.enableRedistributableFirmware = true;
}
