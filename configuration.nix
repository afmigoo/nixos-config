{ ... }:

{
  imports = [
    # Generate on the target machine with `nixos-generate-config`.
    ./hardware-configuration.nix

    ./modules/boot.nix
    ./modules/networking.nix
    ./modules/locale.nix
    ./modules/users.nix
    ./modules/desktop.nix
    ./modules/desktop-files.nix
    ./modules/programs.nix
  ];

  system.stateVersion = "26.11";
}
