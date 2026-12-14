{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    thunar
  ];

  # Thunar: trash, USB auto-mount, phones, network shares
  services.gvfs.enable = true;
}
