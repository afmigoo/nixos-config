{ pkgs, ... }:

# Sway desktop, the same for every user. Topics with real config get their own file.
{
  imports = [
    ./sway.nix
    ./login.nix
    ./audio.nix
    ./bluetooth.nix
    ./power.nix
    ./thunar.nix
    ./fonts.nix
    ./files.nix
    ./mime.nix
    ./user-dirs.nix
  ];

  # Programs used by the sway config, scripts and waybar
  environment.systemPackages = with pkgs; [
    swayidle
    swaybg
    mako
    foot
    xterm # fallback: keeps running when the foot server restarts
    fuzzel
    (rofi.override { rofi-unwrapped = rofi-unwrapped.override { x11Support = false; }; })
    waybar
    autotiling
    grim
    slurp
    swappy
    jq
    libnotify # notify-send
    adwaita-icon-theme # icons for GTK apps
  ];
}
