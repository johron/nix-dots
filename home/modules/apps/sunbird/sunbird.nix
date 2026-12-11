{
  lib,
  stdenvNoCC,
  fetchurl,
  brotli,
  buildFHSEnv,
  appimageTools,
  writeShellScript,
  writeShellScriptBin,
  symlinkJoin,
  makeDesktopItem,
}:

let
  discord = {
    version = "0.1.0.2498";
    distro = "2.0.1";
    channel = "development";
    sha256 = "1c12ce8e1bc7c5b6a90bcc2de2cf85f51de03947c76538f117e437ce8fa523d7";
  };
  loaderHash = "sha256-oATc3veZGv+tT30+uqU2FXZuZ3Tm5eCVXvt7J48EuLA=";

  discord-phoenix = stdenvNoCC.mkDerivation {
    pname = "discord-phoenix-unwrapped";
    inherit (discord) version;

    src = fetchurl {
      url = "https://${discord.channel}.dl2.discordapp.net/distro/phoenix/${discord.channel}/linux/x64/${discord.distro}/full.distro";
      inherit (discord) sha256;
    };

    dontUnpack = true;
    dontFixup = true;
    nativeBuildInputs = [ brotli ];

    installPhase = ''
      mkdir -p $out
      brotli -dc $src | tar -x --no-same-owner -C $out --strip-components=1 files
    '';

    meta = {
      description = "Discord Phoenix (alpha desktop client)";
      license = lib.licenses.unfree;
      platforms = [ "x86_64-linux" ];
    };
  };

  loader = fetchurl {
    url = "https://assets.sunbird.tools/plugins/libphoenix-linux-x86_64.so";
    hash = loaderHash;
  };

  fhs = buildFHSEnv (
    appimageTools.defaultFhsEnvArgs
    // {
      name = "sunbird";

      targetPkgs =
        p:
        (appimageTools.defaultFhsEnvArgs.targetPkgs p)
        ++ (with p; [
          libxkbcommon
          wayland
          pipewire
          libpulseaudio
          alsa-lib
          vulkan-loader
          libva
          libnotify
          libsecret
          openssl
        ]);

      runScript = writeShellScript "sunbird-run" ''
        export LD_PRELOAD="${loader}''${LD_PRELOAD:+:$LD_PRELOAD}"
        for exe in discord-phoenix DiscordDevelopment; do
          [ -x "${discord-phoenix}/bin/$exe" ] && exec "${discord-phoenix}/bin/$exe" "$@"
        done
        echo "sunbird: no Discord executable in ${discord-phoenix}/bin" >&2
        exit 1
      '';
    }
  );

  gate = writeShellScriptBin "sunbird-gate-only" ''
    export SUNBIRD_GATE_ONLY=1
    exec ${fhs}/bin/sunbird "$@"
  '';

  common = {
    icon = "com.discord.libdiscord";
    startupWMClass = "com.discord.libdiscord";
    categories = [
      "Network"
      "InstantMessaging"
    ];
  };
in
symlinkJoin {
  name = "sunbird-${discord.version}";
  paths = [
    fhs
    gate
    (makeDesktopItem (
      common
      // {
        name = "sunbird";
        desktopName = "Sunbird";
        comment = "Discord with Sunbird";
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

  passthru = { inherit discord-phoenix loader; };

  meta = {
    description = "Discord Phoenix with Sunbird";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "sunbird";
  };
}
