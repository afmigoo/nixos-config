{ ... }:

# Programs downloaded from the web expect a normal Linux layout, which NixOS
# doesn't have.
{
  programs.nix-ld.enable = true;

  programs.appimage = {
    enable = true;
    binfmt = true; # ./some.AppImage starts directly
  };
}
