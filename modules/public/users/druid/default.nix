{ presets, pkgs, ... }:

{
  users.users.druid = presets.admin // {
    extraGroups = presets.admin.extraGroups ++ [ "docker" "libvirtd" "vboxusers" ];

    packages = with pkgs; [
    ];
  };

  # Only for repos in druid's home, so other users don't get this identity
  programs.git.config.includeIf."gitdir:/home/druid/".path =
    "${pkgs.writeText "druid-gitconfig" ''
      [user]
        name = Elen Kartina
        email = affenmilchmann@gmail.com
      [init]
        defaultBranch = main
    ''}";
}
