{ ... }:

{
  imports = [
    # Generate on the target machine with `nixos-generate-config`.
    ./hardware-configuration.nix

    ./modules/system
    ./modules/users
  ];

  system.stateVersion = "26.11";
}
