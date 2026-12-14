{ presets, pkgs, ... }:

{
  users.users.druid = presets.admin // {
    extraGroups = presets.admin.extraGroups ++ [ "docker" "libvirtd" ];

    # Installed only for druid.
    packages = with pkgs; [
    ];
  };
}
