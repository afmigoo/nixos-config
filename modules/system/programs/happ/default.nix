{ pkgs, ... }:

# Happ proxy client. The app talks to happd, a root daemon that runs
# xray / sing-box and creates the TUN interface.
let
  happ = pkgs.callPackage ./package.nix { };
in
{
  allowedUnfree = [ "happ" ];

  environment.systemPackages = [ happ ];

  # Same as the happd.service shipped in the .deb
  systemd.services.happd = {
    description = "Happ Process Control Daemon";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      ExecStart = "${happ}/opt/happ/bin/happd";
      Restart = "always";
      RestartSec = "5s";
      StateDirectory = "happd"; # /var/lib/happd
      TimeoutStopSec = "10s";
      KillMode = "mixed";
    };
  };
}
