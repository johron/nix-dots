{
  stdenv,
  fetchzip,
  autoPatchelfHook,
  makeWrapper,
  zlib,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "kotlin-lsp";
  version = "271.3588.0";

  src = fetchzip {
    url = "https://download.jetbrains.com/language-server/kotlin-server/${finalAttrs.version}/kotlin-server-${finalAttrs.version}.tar.gz";
    hash = "sha256-FRCt0tAsYa8Ztgr8k6OO9r6ZeZOT6dIaYAceRtSx0z4=";
    stripRoot = false;
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    zlib
  ];

  autoPatchelfIgnoreMissingDeps = [ "*" ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/kotlin-lsp $out/bin
    cp -r ./* $out/share/kotlin-lsp/

    patchShebangs $out/share/kotlin-lsp
    entry=$(find $out/share/kotlin-lsp -maxdepth 3 -type f \( -name "kotlin-lsp.sh" -o -name "kotlin-lsp" -o -name "intellij-server" \) | head -n 1)
    if [ -z "$entry" ]; then
      echo "Could not find kotlin-lsp entrypoint; archive contents:"
      find $out/share/kotlin-lsp -maxdepth 3
      exit 1
    fi

    chmod +x "$entry"
    makeWrapper "$entry" $out/bin/kotlin-lsp
    runHook postInstall
  '';
})
