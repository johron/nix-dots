{ config, pkgs, ... }:

{
  networking = {
    useDHCP = false;

    networkmanager.enable = true;

    interfaces.eth0.ipv4.addresses = [
      {
        address = "192.168.0.150";
        prefixLength = 24;
      }
    ];

    defaultGateway = {
      address = "192.168.0.1";
      interface = "eth0";
    };

    nameservers = [
      "1.1.1.1"
      "8.8.8.8"
    ];
  };

  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PubkeyAuthentication = true;
      PermitRootLogin = "no";
    };
  };
}
