{ presets, pkgs, ... }:

{
  users.users.games = presets.regular // {
    packages = with pkgs; [
      steam
      gamescope
      modrinth-app
      pcsx2 # PlayStation 2 emulator
      (callPackage ./retroarch.nix { }) # PlayStation 1 emulator
      (callPackage ./psxpackager.nix { }) # PlayStation 1 disc converter
    ];
  };

  allowedUnfree = [
    "steam"
    "steam-unwrapped"
    "modrinth-app"
    "modrinth-app-unwrapped"
  ];

  # Most Steam games need 32-bit graphics drivers
  hardware.graphics.enable32Bit = true;
  # Access to controllers and VR headsets
  hardware.steam-hardware.enable = true;
}
