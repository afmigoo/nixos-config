{ presets, pkgs, ... }:

{
  users.users.games = presets.regular // {
    # Installed only for games.
    packages = with pkgs; [
      pcsx2 # PlayStation 2 emulator
    ];
  };
}
