{ presets, pkgs, ... }:

{
  users.users.steam = presets.regular // {
    # Installed only for steam.
    packages = with pkgs; [
      steam
      gamescope # in a game's launch options: gamescope -f -- %command%
    ];
  };

  # Steam is not open source.
  allowedUnfree = [ "steam" "steam-unwrapped" ];

  # System-wide pieces Steam needs (they don't install Steam for others):
  # 32-bit graphics drivers, which most games need...
  hardware.graphics.enable32Bit = true;
  # ...and device rules for Steam controllers and VR headsets.
  hardware.steam-hardware.enable = true;
}
