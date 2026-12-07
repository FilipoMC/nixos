{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  makeDesktopItem,
  appimage-run,
  icu,
  fontconfig,
  freetype,
  zlib,
  expat,
  libGL,
  libxkbcommon,
  wayland,
  libx11,
  libxext,
  libxrender,
  libxrandr,
  libxinerama,
  libxi,
  libxcursor,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rbwr-overlay";
  version = "2.3.2";

  src = fetchurl {
    url = "https://github.com/Hotment/RBWR-Utility/releases/download/v${finalAttrs.version}/RBWR_APRM_Calculator_linux-x64.AppImage";
    hash = "sha256-hLuoDpHMGTNxCQ/Td51wor4czAfkgB8S0cLDOtbGjjg=";
  };

  dontUnpack = true;
  dontBuild = true;

  nativeBuildInputs = [ makeWrapper ];

  runtimeLibs = [
    icu
    fontconfig
    freetype
    zlib
    expat
    libGL
    libxkbcommon
    wayland
    libx11
    libxext
    libxrender
    libxrandr
    libxinerama
    libxi
    libxcursor
  ];

  desktopItem = makeDesktopItem {
    name = finalAttrs.pname;
    desktopName = "RBWR APRM Calculator";
    comment = "RBWR APRM Calculator";
    exec = finalAttrs.pname;
    terminal = false;
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/${finalAttrs.pname} $out/bin
    mkdir -p $out/share/applications

    install -m755 $src \
      $out/share/${finalAttrs.pname}/application.AppImage

    makeWrapper ${lib.getExe appimage-run} \
      $out/bin/${finalAttrs.pname} \
      --add-flags "$out/share/${finalAttrs.pname}/application.AppImage" \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath finalAttrs.runtimeLibs}

    cp ${finalAttrs.desktopItem}/share/applications/*.desktop \
      $out/share/applications/

    runHook postInstall
  '';

  meta = {
    description = "RBWR APRM Calculator";
    platforms = [ "x86_64-linux" ];
    mainProgram = finalAttrs.pname;
    license = lib.licenses.mit;
  };
})
