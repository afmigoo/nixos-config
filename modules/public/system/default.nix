{ ... }:

# Machine-wide settings: everything here applies to every user.
{
  imports = [
    ./boot.nix
    ./swap.nix
    ./networking.nix
    ./locale.nix
    ./desktop
    ./programs
    ./unfree.nix
    ./virtualisation.nix
  ];
}
