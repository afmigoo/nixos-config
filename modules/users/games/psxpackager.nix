{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  icu,
  openssl,
  zlib,
}:

# Converts PlayStation 1 disc images to EBOOT.PBP and back.
# Repackaged from the official Linux build.
stdenv.mkDerivation rec {
  pname = "psxpackager";
  version = "1.8.0";

  src = fetchurl {
    url = "https://github.com/RupertAvery/PSXPackager/releases/download/v${version}/psxpackager-linux-x64.tar.gz";
    hash = "sha256-3sHbk2iHK30E3KDRZn8GOgV3eskLst3xsF1pwQC8UYI=";
  };

  nativeBuildInputs = [ autoPatchelfHook makeWrapper ];
  buildInputs = [ stdenv.cc.cc.lib zlib ];

  # The app is stored inside the .NET binary; stripping would remove it.
  dontStrip = true;

  # .NET loads icu and openssl at runtime, so autoPatchelf can't see them.
  installPhase = ''
    runHook preInstall

    mkdir -p $out/opt/psxpackager $out/bin
    cp -r . $out/opt/psxpackager/
    makeWrapper $out/opt/psxpackager/psxpackager $out/bin/psxpackager \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ icu openssl ]}

    runHook postInstall
  '';

  meta = {
    description = "Converts PlayStation 1 disc images to EBOOT.PBP and back";
    homepage = "https://github.com/RupertAvery/PSXPackager";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "psxpackager";
  };
}
