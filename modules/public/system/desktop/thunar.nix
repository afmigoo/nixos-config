{ pkgs, ... }:

{
  programs.thunar = {
    enable = true;
    plugins = [ pkgs.thunar-archive-plugin ]; # Extract and Compress in the menu
  };
  # The plugin only works with a few archive apps; Xarchiver is not one of them
  environment.systemPackages = [ pkgs.engrampa ];

  # Trash, USB auto-mount, phones, network shares
  services.gvfs.enable = true;
  # Image thumbnails
  services.tumbler.enable = true;
}
