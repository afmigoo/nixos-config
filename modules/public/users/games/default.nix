{ config, presets, pkgs, ... }:

let
  steam = config.programs.steam.package;
in
{
  users.users.games = presets.regular // {
    packages = with pkgs; [
      steam
      steam.run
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

  # What programs.steam.enable sets, without installing Steam for every user
  programs.steam.extraPackages = config.programs.steam.fontPackages;
  hardware.graphics.enable32Bit = true;
  hardware.steam-hardware.enable = true;
}
