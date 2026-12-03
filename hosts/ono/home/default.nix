{
  config,
  pkgs,
  lib,
  ...
}:

{
  imports = [
    ../../../home/modules/system/base.nix

    ../../../home/modules/desktop/hyprland
    ./hyprland.nix

    ../../../home/modules/secrets/sops.nix
    ../../../home/modules/ssh

    ../../../home/modules/apps/alacritty.nix
    ../../../home/modules/apps/firefox.nix
    ../../../home/modules/apps/sonora.nix
    ../../../home/modules/apps/fish
    ../../../home/modules/apps/helix
    ../../../home/modules/apps/tmux
    ../../../home/modules/apps/sunbird
  ];
}
