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
}
