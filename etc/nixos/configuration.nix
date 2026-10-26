

#          ██████╗ ██████╗ ███╗   ██╗███████╗██╗ ██████╗
#         ██╔════╝██╔═══██╗████╗  ██║██╔════╝██║██╔════╝
#         ██║     ██║   ██║██╔██╗ ██║█████╗  ██║██║  ███╗
#         ██║     ██║   ██║██║╚██╗██║██╔══╝  ██║██║   ██║
#         ╚██████╗╚██████╔╝██║ ╚████║██║     ██║╚██████╔╝██╗
#          ╚═════╝ ╚═════╝ ╚═╝  ╚═══╝╚═╝     ╚═╝ ╚═════╝ ╚═╝
#
#                                               ███╗   ██╗██╗██╗  ██╗
#                                               ████╗  ██║██║╚██╗██╔╝
#                                               ██╔██╗ ██║██║ ╚███╔╝
#                                               ██║╚██╗██║██║ ██╔██╗
#                                               ██║ ╚████║██║██╔╝ ██╗
#                                               ╚═╝  ╚═══╝╚═╝╚═╝  ╚═╝

{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];


# ---------------------------------------------------------------------------------------


# 志巣天無 
# System
  networking = {
    hostName = "aethctl-nix";
    networkmanager.enable = true;
  };

  time.timeZone = "Europe/London";

  i18n.defaultLocale = "en_GB.UTF-8";

  console.keyMap = "uk";

  services.xserver.xkb = {
    layout = "gb";
    variant = "";
  };

  system.stateVersion = "26.05";


# ---------------------------------------------------------------------------------------


# 舞都 
# BOOT
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 10;
  };

  boot.loader.efi.canTouchEfiVariables = true;


# ---------------------------------------------------------------------------------------


# 仁楠
# Nix
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    auto-optimise-store = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nixpkgs.config.allowUnfree = true;


# ---------------------------------------------------------------------------------------


# 由座
# User
  users.users.aether = {
    isNormalUser = true;
    uid = 1000;
    home = "/home/aether";
    createHome = true;

    extraGroups = [
      "wheel"
      "networkmanager"
      "audio"
      "video"
      "input"
    ];
  };


# ---------------------------------------------------------------------------------------


# 志絵流 
# Shell
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;

    interactiveShellInit = ''
      if command -v fastfetch >/dev/null 2>&1; then
        fastfetch
      fi
    '';

    shellAliases = {
      confignix      =    "sudo -E nvim /etc/nixos/configuration.nix";
      hardwarenix     =    "sudo -E nvim /etc/nixos/hardware-configuration.nix";
      flakenix       =    "sudo -E nvim /etc/nixos/flake.nix";
      nixos           =    "cd /etc/nixos";
      update          =    "sudo nixos-rebuild switch --flake /etc/nixos#aethctl-nix";
      clean           =    "sudo nix-collect-garbage -d";
      optimise        =    "sudo nix-store --optimise";
      errors          =    "journalctl -p 3 -xb";
      generations     =    "sudo nixos-rebuild list-generations";
      treecfg         =    "tree /etc/nixos -L 2";
      cd-ryoku        =    "cd ~/Projects/Ryoku-on-NixOS";
      dc              =    "npx @wonderwhy-er/desktop-commander@latest remote";
      ryoku-to-do     =    "nvim ~/Documents/ryoku-to-do.txt";
    };
  };

  users.defaultUserShell = pkgs.zsh;
  environment.localBinInPath = true;


# ---------------------------------------------------------------------------------------


# 美治悠亜留頭 
# NVIDIA
  services.xserver.videoDrivers = [
    "nvidia"
  ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    nvidiaSettings = true;

    package =
      config.boot.kernelPackages.nvidiaPackages.latest;

    powerManagement = {
      enable = true;
      kernelSuspendNotifier = true;
    };

    moduleParams.nvidia.NVreg_TemporaryFilePath =
      "/var/tmp";
  };


# ---------------------------------------------------------------------------------------


# 沙運
# Audio
  services.pulseaudio.enable = false;

  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;

    alsa = {
      enable = true;
      support32Bit = true;
    };

    pulse.enable = true;
    wireplumber.enable = true;
  };


# ---------------------------------------------------------------------------------------


# 葉阿瑠怒宇阿瑠枝
# Hardware
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };


# ---------------------------------------------------------------------------------------


#出巣久東蒲
# Desktop
  services.xserver.enable = true;

  services.displayManager = {
    sddm.enable = true;
    defaultSession = "plasma";
  };

  services.desktopManager.plasma6.enable = true;

  security.polkit.enable = true;

  services = {
    flatpak.enable = true;
    fwupd.enable = true;
    udisks2.enable = true;
    gvfs.enable = true;
  };


# ---------------------------------------------------------------------------------------


# 華民具 
# Gaming
  programs.steam.enable = true;
  programs.gamemode.enable = true;


# ---------------------------------------------------------------------------------------


# 波慶慈須
# Packages
  environment.systemPackages = with pkgs; [
    # Development
    neovim
    lua5_1
    lua51Packages.luarocks
    nano
    vim
    go
    nixd
    gopls
    clang-tools
    qt6.qtdeclarative
    git
    lazygit
    zed-editor

    # Browsers / Social
    vesktop
    firefox

    # Media
    vlc
    spotify

    # Terminal / CLI
    kitty
    fastfetch
    cava
    cmatrix
    cbonsai
    starship
    lavat
    cowsay
    mapscii
    aalib
    dysk
    fetch

    # System
    curl
    wget
    pciutils
    usbutils
    btop
    tree
    unzip
    ripgrep
    fd
    jq
    playerctl
    pavucontrol
    parsec-bin
    nautilus
    vscode
    python3
    librepods

    # Wayland
    wl-clipboard
    grim
    slurp
    hyprpaper

    # Appearance
    matugen
    awww
    imagemagick
    papirus-icon-theme
    adwaita-icon-theme
    hicolor-icon-theme
    bibata-cursors
    nwg-look
    glib
    dconf
    gsettings-desktop-schemas

    # Gaming
    mangohud
    protonup-qt
    prismlauncher
    gamescope
    desmume

    # Creation
    obs-studio
    gimp
    krita

    # Applications
    bazaar
  ];


# ---------------------------------------------------------------------------------------

# Thermalright AIO LCD
services.udev.extraRules = ''
  # HID interface
  SUBSYSTEM=="hidraw", ATTRS{idVendor}=="0416", ATTRS{idProduct}=="5302", MODE="0660", GROUP="video", TAG+="uaccess"

  # USB interface used by TRCC's PyUSB backend
  SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="0416", ATTR{idProduct}=="5302", MODE="0660", GROUP="video", TAG+="uaccess"
   '';

  systemd.user.services.trcc = {
    description = "Thermalright LCD Control Daemon";

  wantedBy = [ "default.target" ];
    after = [ "graphical-session.target" ];

  serviceConfig = {
    Type = "simple";
    ExecStart = "/run/current-system/sw/bin/trcc daemon";
    Restart = "on-failure";
    RestartSec = 5;
   };
  };


#須東礼治
# Storage
  fileSystems."/mnt/HDD" = {
    device =
      "/dev/disk/by-uuid/eda181a4-a42a-4476-b3e7-4f865cb8ed7e";

    fsType = "ext4";

    options = [
      "defaults"
      "nofail"
    ];
  };
}
