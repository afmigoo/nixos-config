{ ... }:

# System-wide pieces Steam needs. Steam itself is installed
# only for the steam user (see users.nix).
{
  allowedUnfree = [ "steam" "steam-unwrapped" ];

  # 32-bit graphics drivers: most games need them.
  hardware.graphics.enable32Bit = true;

  # Device rules for Steam controllers and VR headsets.
  hardware.steam-hardware.enable = true;
}
