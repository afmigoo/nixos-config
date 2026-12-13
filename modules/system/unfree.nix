{ config, lib, ... }:

# Non-free packages are refused unless their name is in `allowedUnfree`.
# Any module can add names to the list.
{
  options.allowedUnfree = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Names of non-free packages allowed on this system.";
  };

  config.nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) config.allowedUnfree;
}
