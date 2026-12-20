{ ... }:

# Every folder in modules/ is one repo: this one is modules/public, others
# can be cloned next to it and are git-ignored. Each has a default.nix.
# Folders must be real directories, not symlinks: readDir skips symlinks.
let
  entries = builtins.readDir ./modules;
  repos = builtins.filter (name: entries.${name} == "directory") (builtins.attrNames entries);
in
{
  imports = [
    # Generate on the target machine with `nixos-generate-config`.
    ./hardware-configuration.nix
  ] ++ map (name: ./modules + "/${name}") repos;

  system.stateVersion = "26.11";
}
