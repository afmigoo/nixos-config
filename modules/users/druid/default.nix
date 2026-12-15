{ presets, pkgs, ... }:

{
  users.users.druid = presets.admin // {
    extraGroups = presets.admin.extraGroups ++ [ "docker" "libvirtd" "vboxusers" ];

    packages = with pkgs; [
    ];
  };
}
