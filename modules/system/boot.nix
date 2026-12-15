{ ... }:

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.loader.systemd-boot.configurationLimit = 8;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Nix builds give way to the desktop. Doesn't cover `sudo nixos-rebuild`,
  # which builds as root.
  systemd.services.nix-daemon.serviceConfig.Nice = 10;
}
