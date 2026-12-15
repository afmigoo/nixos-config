{ ... }:

{
  # UEFI boot with systemd-boot
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Show only the 8 newest generations in the boot menu
  boot.loader.systemd-boot.configurationLimit = 8;

  # Delete generations older than 14 days, once a week
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Nix builds give way to the desktop. Doesn't cover `sudo nixos-rebuild`,
  # which builds as root: use `sudo nice -n 10 nixos-rebuild switch`.
  systemd.services.nix-daemon.serviceConfig.Nice = 10;
}
