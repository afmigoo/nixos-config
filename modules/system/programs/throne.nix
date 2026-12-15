{ ... }:

# Throne proxy client (the new name of NekoBox / nekoray).
# Don't run it in TUN mode together with Happ: both would change the routes.
{
  programs.throne = {
    enable = true;
    tunMode.enable = true; # allow sending all traffic through the proxy
  };
}
