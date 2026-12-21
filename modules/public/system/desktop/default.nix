{ ... }:

# Sway desktop, the same for every user. The look, sway config, bar and menus
# come from the rice; this machine adds input and outputs.
{
  imports = [
    (builtins.fetchTarball {
      url = "https://github.com/afmigoo/nixos-signalis-sway/archive/v0.1.1.tar.gz";
      sha256 = "0yfb2761x4zp0gx2mqn2h3kwdl6w6hnvky51wsv4fqiwqbimsp38";
    })
    ./audio.nix
    ./bluetooth.nix
    ./power.nix
    ./thunar.nix
    ./mime.nix
    ./user-dirs.nix
  ];

  environment.etc = {
    "sway/config.d/input".source = ../../etc/sway/config.d/input;
    "sway/config.d/output".source = ../../etc/sway/config.d/output;
  };

  signalis.wallpapers = [ ../../etc/backgrounds ];
}
