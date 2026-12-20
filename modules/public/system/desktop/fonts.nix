{ pkgs, ... }:

{
  fonts.packages = with pkgs; [
    noto-fonts # sway and mako
    font-awesome # waybar icons
    roboto # waybar
    intel-one-mono # foot
    nerd-fonts.symbols-only # power menu icons
    noto-fonts-color-emoji # emoji fallback everywhere
  ];
}
