{ pkgs, ... }:

let
  # Regular user: no sudo.
  regular = {
    isNormalUser = true;
    extraGroups = [ "video" ];
    initialPassword = "changeme"; # change with `passwd` after first login
  };

  # Admin user: regular + sudo and network management.
  admin = regular // {
    extraGroups = [ "wheel" "networkmanager" "video" ];
  };
in
{
  users.users.druid = admin;

  # Steam is installed only for this user.
  users.users.steam = regular // {
    packages = [ pkgs.steam ];
  };

}
