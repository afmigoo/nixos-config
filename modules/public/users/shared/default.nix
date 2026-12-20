{ ... }:

# Passes the presets to every module as the `presets` argument.
{
  _module.args.presets = import ./presets.nix;
}
