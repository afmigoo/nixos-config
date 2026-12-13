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
    ./modules/gaming.nix
    ./modules/unfree.nix
  ]
  # Machine-local settings, git-ignored. Loaded only if the file exists.
  ++ (if builtins.pathExists ./modules/private.nix then [ ./modules/private.nix ] else [ ]);

  system.stateVersion = "26.11";
}
