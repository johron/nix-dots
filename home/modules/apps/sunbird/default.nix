{ inputs, pkgs, ... }:

{
  home.packages = [
    inputs.sunbird.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
