{ lib, ... }:

{
  imports = [
    # Generate on the target machine with `nixos-generate-config`.
    ./hardware-configuration.nix

    ./modules/system
    ./modules/users
  ]
  # Optional: a separate private repo, cloned into modules/private.
  ++ lib.optional (builtins.pathExists ./modules/private) ./modules/private;

  system.stateVersion = "26.11";
}
