# Base settings for user accounts. Use with `//` and add to them.
rec {
  regular = {
    isNormalUser = true;
    extraGroups = [ "video" ];
    initialPassword = "changeme"; # change with `passwd` after first login
  };

  admin = regular // {
    extraGroups = regular.extraGroups ++ [ "wheel" "networkmanager" ];
  };
}
