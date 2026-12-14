{ pkgs, ... }:

# Packet capture GUI. Capturing is allowed for members of the
# `wireshark` group (dumpcap gets the needed capabilities);
# add the group to a user's extraGroups to let them capture.
{
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark; # Qt GUI; the default is the CLI-only build
  };
}
