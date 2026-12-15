{ presets, pkgs, ... }:

{
  users.users.games = presets.regular // {
    # Installed only for games.
    packages = with pkgs; [
      modrinth-app # Minecraft launcher with mods
      pcsx2 # PlayStation 2 emulator
    ];
  };

  # Modrinth's code is open, but its branding is not.
  allowedUnfree = [ "modrinth-app" "modrinth-app-unwrapped" ];
}
