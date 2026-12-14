{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  # libraries the bundled binaries need but the .deb does not ship
  openssl,
  fontconfig,
  freetype,
  libGL,
  libx11,
  libxcb,
  wayland,
  zlib,
  e2fsprogs,
  libgpg-error,
  xkeyboard-config,
}:

# Happ proxy client, repackaged from the official .deb.
# It ships its own Qt in opt/happ/lib; autoPatchelfHook points every
# binary at those libraries and fails the build if one is missing.
stdenv.mkDerivation rec {
  pname = "happ";
  version = "4.8.17";

  src = fetchurl {
    url = "https://github.com/Happ-proxy/happ-desktop/releases/download/${version}/Happ.linux.x64.deb";
    hash = "sha256-031fS1IG0vzapL2yPy1ZCZQHJZJnx0PAtqk8h7mnC0s=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib # libstdc++
    openssl
    fontconfig
    freetype
    libGL
    libx11
    libxcb
    wayland
    zlib
    e2fsprogs # libcom_err (bundled kerberos)
    libgpg-error # bundled libgcrypt
  ];

  # Only used by Qt's old wl-shell plugin; sway uses xdg-shell.
  autoPatchelfIgnoreMissingDeps = [ "libQt6WlShellIntegration.so.6" ];

  unpackPhase = "dpkg-deb -x $src .";

  # Look for libraries in the bundled lib folder first
  preFixup = ''
    addAutoPatchelfSearchPath $out/opt/happ/lib
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/opt $out/bin $out/share
    cp -r opt/happ $out/opt/
    cp -r usr/share/applications usr/share/icons usr/share/mime $out/share/

    # Qt loads OpenSSL with dlopen at runtime, so autoPatchelf can't see it.
    # The bundled xkbcommon looks for keyboard layouts in Debian's
    # /usr/share/X11/xkb. (Wayland vs X11 is chosen in Happ's own settings.)
    makeWrapper $out/opt/happ/bin/Happ $out/bin/happ \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ openssl ]} \
      --set-default XKB_CONFIG_ROOT ${xkeyboard-config}/share/X11/xkb
    substituteInPlace $out/share/applications/Happ.desktop \
      --replace-fail "/opt/happ/bin/Happ" "$out/bin/happ"

    runHook postInstall
  '';

  meta = {
    description = "Happ proxy client (xray / sing-box)";
    homepage = "https://www.happ.su";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "happ";
  };
}
