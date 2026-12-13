# Base settings for user accounts. Use with `//` and add to them.
rec {
  # Regular user: no sudo.
  regular = {
    isNormalUser = true;
    extraGroups = [ "video" ];
    initialPassword = "changeme"; # change with `passwd` after first login
  };

  # Admin user: regular + sudo and network management.
  admin = regular // {
    extraGroups = regular.extraGroups ++ [ "wheel" "networkmanager" ];
  };
}
