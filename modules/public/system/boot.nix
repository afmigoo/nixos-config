{ ... }:

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.loader.systemd-boot.configurationLimit = 8;

  # Both timers catch up after start if the laptop was off at that time.
  nix.gc = {
    automatic = true;
    dates = "04:00";
    options = "--delete-older-than 30d";
  };

  # Stores identical files once. After gc, so it has less to scan.
  nix.optimise = {
    automatic = true;
    dates = "05:00";
  };

  # Nix builds give way to the desktop. Doesn't cover `sudo nixos-rebuild`,
  # which builds as root.
  nix.daemonCPUSchedPolicy = "idle";
  nix.daemonIOSchedClass = "idle";
}
