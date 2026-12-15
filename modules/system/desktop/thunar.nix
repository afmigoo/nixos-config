{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    thunar
  ];

  # Trash, USB auto-mount, phones, network shares
  services.gvfs.enable = true;
}
