{ pkgs, ... }:

# Happ proxy client. The app talks to happd, a root daemon that runs
# xray / sing-box and creates the TUN interface.
#
# Status (tested in a VirtualBox VM, 2026-12-14):
# - works: package builds, happd runs, the app connects to it,
#   HTTPS works (OpenSSL), the window opens.
# - VM only: the app picks X11 / OpenGL itself and crashes without a GPU.
#   Fixed per user in ~/.config/Happ.conf, under [Preferences]:
#     platformPlugin=Wayland
#     graphicsBackend=Software
#   On real hardware the defaults may work; try them first.
# - not tested yet: connecting with a subscription (tun interface, traffic).
#   If the tunnel comes up but nothing loads, try in networking.nix:
#     networking.firewall.checkReversePath = "loose";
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
