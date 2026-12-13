{ ... }:

# Makes the presets available to every module as the `presets` argument,
# including user folders that come from other repos.
{
  _module.args.presets = import ./presets.nix;
}
