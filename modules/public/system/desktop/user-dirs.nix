{ pkgs, ... }:

# Creates Downloads, Pictures and the other standard folders at login.
{
  environment.systemPackages = [ pkgs.xdg-user-dirs ];

  systemd.user.services.user-dirs = {
    description = "Create standard home folders";
    wantedBy = [ "sway-session.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.xdg-user-dirs}/bin/xdg-user-dirs-update";
    };
  };
}
