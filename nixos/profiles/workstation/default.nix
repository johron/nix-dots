{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{
  imports = [
    ./boot-splash.nix
  ];

  environment.systemPackages = with pkgs; [
    lf
    jq
    gh
    git
    git-lfs
    wget
    wine
    curl
    htop
    unzip
    seatd
    gparted
    dnsmasq
    pciutils
    playerctl
    p7zip-rar
    fastfetch
    pkg-config
    kdePackages.qt6ct
    lxqt.lxqt-policykit
    google-fonts
    ffmpeg_7-full
    proton-vpn
    cups-pk-helper
    cava
    spotify
    #feishin
    obsidian
    inkscape
    f3d
    chromium
    mediawriter
    translate-shell
    bitwarden-desktop
    brightnessctl
    kdePackages.kio-extras
    cifs-utils
    webcamoid
    slack
    rage
    signal-desktop
    lmstudio
    vesktop

    inputs.something-x.packages.${pkgs.stdenv.hostPlatform.system}.something-x
    inputs.onthespot.packages.${pkgs.stdenv.hostPlatform.system}.default

    inputs.grieg.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.plis.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  services.samba = {
    enable = true;
    openFirewall = true;
  };

  services.samba-wsdd.enable = true;

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  services.flatpak = {
    enable = true;
    packages = [
      "com.github.tchx84.Flatseal"
      "com.dec05eba.gpu_screen_recorder"
      "com.ultimaker.cura"
      # { flatpakref = "https://popovpsk.github.io/pawse/pawse.flatpakref"; sha256="1vrx7pbvrk713msarhvc6r1pkn8bcblhwflfmxawqvmjw50x6xp0"; }
    ];
  };

  programs.librepods.enable = true;
  programs.fish.enable = true;

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      adwaita-fonts
      jetbrains-mono
      nerd-fonts.jetbrains-mono
      google-fonts
      material-symbols
      material-icons
    ];
    fontconfig = {
      enable = true;
      defaultFonts = {
        sansSerif = [ "Adwaita Sans" ];
        monospace = [
          "JetBrains Mono"
          "Adwaita Mono"
        ];
      };
    };
  };

  environment.variables = {
    QT_QPA_PLATFORMTHEME = "qt6ct";
  };

  services.xserver.xkb = {
    layout = "no";
    variant = "winkeys";
    options = "compose:rctrl";
  };

  console.keyMap = "no";

  services.udev.extraHwdb = ''
    evdev:name:AT Translated Set 2 keyboard:*
      KEYBOARD_KEY_3a=f12

    evdev:input:b*v*p*e*
      KEYBOARD_KEY_3a=f12
  '';

  services.libinput = {
    enable = true;
    touchpad = {
      naturalScrolling = false;
      tapping = true;
      clickMethod = "clickfinger";
    };
    mouse = {
      accelProfile = "flat";
    };
  };

  time.timeZone = "Europe/Oslo";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "nn_NO.UTF-8";
    LC_IDENTIFICATION = "nn_NO.UTF-8";
    LC_MEASUREMENT = "nn_NO.UTF-8";
    LC_MONETARY = "nn_NO.UTF-8";
    LC_NAME = "nn_NO.UTF-8";
    LC_NUMERIC = "nn_NO.UTF-8";
    LC_PAPER = "nn_NO.UTF-8";
    LC_TELEPHONE = "nn_NO.UTF-8";
    LC_TIME = "nn_NO.UTF-8";
  };

  security.polkit.enable = true;

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [ ];
  };

  programs.firefox = {
    enable = true;
  };
  programs.noisetorch.enable = true;

  services.upower.enable = true;
  powerManagement.powertop.enable = true;

  services.accounts-daemon.enable = true;

  services.dbus = {
    enable = true;
    packages = with pkgs; [ cups-pk-helper ];
  };

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
    flake = "$HOME/nix-dots/";
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.seatd.enable = true;
  services.gvfs.enable = true;

  programs.virt-manager.enable = true;

  virtualisation = {
    libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        vhostUserPackages = [ pkgs.virtiofsd ];
      };
    };
    docker = {
      enable = true;
      storageDriver = lib.mkDefault "btrfs";
    };
  };

  qt.enable = true;

  systemd.user.settings.Manager = {
    DefaultTimeoutStopSec = "10s";
  };
}
