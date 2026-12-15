{ presets, pkgs, ... }:

{
  users.users.steam = presets.regular // {
    packages = with pkgs; [
      steam
      gamescope
    ];
  };

  allowedUnfree = [ "steam" "steam-unwrapped" ];

  # Most games need 32-bit graphics drivers
  hardware.graphics.enable32Bit = true;
  # Access to controllers and VR headsets
  hardware.steam-hardware.enable = true;
}
