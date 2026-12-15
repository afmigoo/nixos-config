{ presets, pkgs, ... }:

{
  users.users.games = presets.regular // {
    # Installed only for games.
    packages = with pkgs; [
      modrinth-app # Minecraft launcher with mods
      pcsx2 # PlayStation 2 emulator
      (callPackage ./retroarch.nix { }) # PlayStation 1 emulator
      (callPackage ./psxpackager.nix { }) # PlayStation 1 disc converter
    ];
  };

  # Modrinth's code is open, but its branding is not.
  allowedUnfree = [ "modrinth-app" "modrinth-app-unwrapped" ];
}
