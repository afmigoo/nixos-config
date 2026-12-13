{ ... }:

# Machine-wide settings: everything here applies to every user.
{
  imports = [
    ./boot.nix
    ./networking.nix
    ./locale.nix
    ./desktop.nix
    ./desktop-files.nix
    ./programs.nix
    ./unfree.nix
  ];
}
