{ pkgs, lib, ... }:
{
  environment.systemPackages = with pkgs; [
    prismlauncher
    nvidia-vaapi-driver
    SDL2
    dualsensectl
    chiaki-ng
  ];

  services.flatpak = {
    enable = true;
    packages = [
      "org.vinegarhq.Sober"
      "org.vinegarhq.Vinegar"
      "io.github.C_Yassin.FlameGet"
      "com.lunarclient.LunarClient"
    ];
  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    gamescopeSession = {
      enable = true;
    };
  };
}
