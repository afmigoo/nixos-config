{ ... }:

{
  users.users.druid = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" ];
    initialPassword = "changeme"; # change with `passwd` after first login
  };
}
