{ ... }:

# Sway desktop, the same for every user. The look, sway config, bar and menus
# come from the rice; this machine adds input and outputs.
{
  imports = [
    (builtins.fetchTarball {
      url = "https://github.com/afmigoo/nixos-signalis-sway/archive/v0.1.0.tar.gz";
      sha256 = "02jjxk156flmw27kkiav8mz9qgd1g4y17sykzgsdwz5ahaxm384c";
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
