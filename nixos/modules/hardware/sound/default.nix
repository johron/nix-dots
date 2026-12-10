{ config, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    alsa-utils
    pavucontrol
    pipewire.jack
  ];

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
}
