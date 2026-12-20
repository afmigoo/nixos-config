{ pkgs, ... }:

# Capturing needs the `wireshark` group.
{
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark; # Qt GUI; the default is the CLI-only build
  };
}
