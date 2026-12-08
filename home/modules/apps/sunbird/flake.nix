{
  description = "Sunbird";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      lib = pkgs.lib;

      discordVersion = "0.1.0.2498";
      discordHash = "1c12ce8e1bc7c5b6a90bcc2de2cf85f51de03947c76538f117e437ce8fa523d7";

      loaderUrl = "https://assets.sunbird.tools/plugins/libphoenix-linux-x86_64.so";
      loaderHash = "sha256-hfap/6JqUrynlUGTuF1T8G3JWeLfM23AZhaIHlByaz8=";

      discord-phoenix = pkgs.stdenvNoCC.mkDerivation {
        pname = "discord-phoenix-unwrapped";
        version = discordVersion;

        src = pkgs.fetchurl {
          url = "https://development.dl2.discordapp.net/distro/phoenix/development/linux/x64/2.0.1/full.distro";
          sha256 = discordHash;
        };

        dontUnpack = true;
        dontFixup = true;
        nativeBuildInputs = [ pkgs.brotli ];

        installPhase = ''
          mkdir -p $out
          brotli -dc $src | tar -x --no-same-owner -C $out --strip-components=1 files
        '';

        meta = {
          description = "Discord Phoenix (alpha desktop client)";
          license = lib.licenses.unfree;
          platforms = [ system ];
        };
      };

      loader = pkgs.fetchurl {
        url = loaderUrl;
        hash = loaderHash;
      };

      fhs = pkgs.buildFHSEnv (
        pkgs.appimageTools.defaultFhsEnvArgs
        // {
          name = "sunbird";

          targetPkgs =
            p:
            (pkgs.appimageTools.defaultFhsEnvArgs.targetPkgs p)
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

          runScript = pkgs.writeShellScript "sunbird-run" ''
            export LD_PRELOAD="${loader}''${LD_PRELOAD:+:$LD_PRELOAD}"
            exec ${discord-phoenix}/bin/discord-phoenix "$@"
          '';
        }
      );

      gate = pkgs.writeShellScriptBin "sunbird-gate-only" ''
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

      sunbird = pkgs.symlinkJoin {
        name = "sunbird-${discordVersion}";
        paths = [
          fhs
          gate
          (pkgs.makeDesktopItem (
            common
            // {
              name = "sunbird";
              desktopName = "Sunbird";
              comment = "Discord with Sunbird";
              exec = "sunbird %U";
              mimeTypes = [ "x-scheme-handler/discord" ];
            }
          ))
          (pkgs.makeDesktopItem (
            common
            // {
              name = "sunbird-gate-only";
              desktopName = "Sunbird (access gate only)";
              comment = "Discord past the access gate, without plugins";
              exec = "sunbird-gate-only %U";
            }
          ))
        ];
        meta.mainProgram = "sunbird";
      };
    in
    {
      packages.${system} = {
        inherit discord-phoenix sunbird;
        default = sunbird;
      };
      overlays.default = final: prev: { inherit sunbird; };
    };
}
