{
  lib,
  stdenvNoCC,
  fetchurl,
  appimage-run,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
}:

let
  build = "gef01fa9";

  appimage = fetchurl {
    url = "https://dl.redeem.saarland/desktop/${build}/linux-x64.AppImage";
    hash = "sha256-fnaAoyiDIgMgkk+hsIZiS0HeIwP44hjSH4ZyP8kW01k=";
  };

  loader = fetchurl {
    url = "https://assets.sunbird.tools/plugins/libphoenix-linux-x86_64.so";
    hash = "sha256-KWJ2Vrw8wLy3UDr9zCRxgvaT0qgY9XRvfxLQHUipevQ=";
  };

  common = {
    comment = "Discord with Sunbird";
    icon = "com.discord.libdiscord";
    startupWMClass = "com.discord.libdiscord";
    categories = [
      "Network"
      "InstantMessaging"
    ];
  };
in
stdenvNoCC.mkDerivation {
  pname = "sunbird";
  version = build;

  dontUnpack = true;
  nativeBuildInputs = [
    makeWrapper
    copyDesktopItems
  ];

  desktopItems = [
    (makeDesktopItem (
      common
      // {
        name = "sunbird";
        desktopName = "Sunbird";
        exec = "sunbird %U";
        mimeTypes = [ "x-scheme-handler/discord" ];
      }
    ))
    (makeDesktopItem (
      common
      // {
        name = "sunbird-gate-only";
        desktopName = "Sunbird (access gate only)";
        comment = "Discord past the access gate, without plugins";
        exec = "sunbird-gate-only %U";
      }
    ))
  ];

  installPhase = ''
    runHook preInstall

    makeWrapper ${lib.getExe appimage-run} $out/bin/sunbird \
      --add-flags ${appimage} \
      --prefix LD_PRELOAD : ${loader}

    makeWrapper ${lib.getExe appimage-run} $out/bin/sunbird-gate-only \
      --add-flags ${appimage}

    runHook postInstall
  '';

  meta = {
    description = "Sunbird plugin loader for Discord Phoenix (alpha)";
    platforms = [ "x86_64-linux" ];
    mainProgram = "sunbird";
  };
}
