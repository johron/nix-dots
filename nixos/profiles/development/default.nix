{ pkgs, lib, ... }:
{
  environment.systemPackages = with pkgs; [
    vscode
    gdb
    onefetch
    graphite-cli
    tmux
    live-server

    jetbrains.idea
  ];

  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    nix-direnv.enable = true;
  };
}
