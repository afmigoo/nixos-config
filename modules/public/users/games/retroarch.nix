{
  wrapRetroArch,
  libretro,
  retroarch-assets,
  retroarch-joypad-autoconfig,
}:

# RetroArch runs emulators as "cores"; add more from `libretro` here.
# PlayStation 1 needs a BIOS file in ~/.config/retroarch/system
wrapRetroArch {
  cores = [
    libretro.swanstation # PlayStation 1, a fork of DuckStation
  ];
  settings = {
    # Menu icons and button layouts for known controllers
    assets_directory = "${retroarch-assets}/share/retroarch/assets";
    joypad_autoconfig_dir = "${retroarch-joypad-autoconfig}/share/libretro/autoconfig";
  };
}
