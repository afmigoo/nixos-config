{ ... }:

# Public part of the config. Other repos in modules/ use the same layout:
# system/, users/ and etc/ next to a default.nix.
{
  imports = [
    ./system
    ./users
  ];
}
