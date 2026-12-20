# Base settings for user accounts. Use with `//` and add to them.
# No password is set here: a new user is locked until root runs
# `passwd <user>`, see README.md.
rec {
  regular = {
    isNormalUser = true;
    extraGroups = [ "video" ];
  };

  admin = regular // {
    extraGroups = regular.extraGroups ++ [ "wheel" "networkmanager" ];
  };
}
