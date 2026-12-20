{ pkgs, ... }:

# Torrent client. The port must match the one each user sets in
# qBittorrent: Options > Connection > Listening Port.
{
  environment.systemPackages = [ pkgs.qbittorrent ];

  networking.firewall = {
    allowedTCPPorts = [ 3201 ];
    allowedUDPPorts = [ 3201 ];
  };
}
