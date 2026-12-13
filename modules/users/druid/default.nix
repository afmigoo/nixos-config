{ presets, pkgs, ... }:

{
  users.users.druid = presets.admin // {
    # Installed only for druid.
    packages = with pkgs; [
    ];
  };
}
