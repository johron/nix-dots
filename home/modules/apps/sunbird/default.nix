{ inputs, pkgs, ... }:

{
  home.packages = [ (pkgs.callPackage ./sunbird.nix { }) ];
}
