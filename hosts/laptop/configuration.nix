{
  self,
  pkgs,
  ...
}:
{
  imports = [
    ./config
  ];

  boot = {
    plymouth.enable = true;
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
  };

  users.users = {
    luisgois = {
      isNormalUser = true;
      extraGroups = [
        "docker"
        "libvirtd"
        "networkmanager"
        "lp"
        "wheel"
      ];
      initialPassword = "123456";
      shell = pkgs.zsh;
    };

    dev = {
      isNormalUser = true;
      initialPassword = "123456";
    };
  };

  home-manager.users = {
    luisgois = _: { imports = [ "${self}/homes/luisgois" ]; };
    dev = _: { imports = [ "${self}/homes/dev" ]; };
  };

  environment = {
    variables = {
      TERM = "screen-256color";
    };

    systemPackages = [
      pkgs.bat
      pkgs.btop
      pkgs.cowsay
      pkgs.curl
      pkgs.fastfetch
      pkgs.htop
      pkgs.lolcat
      pkgs.moreutils
      pkgs.sshfs
      pkgs.tldr
      pkgs.tmux
      pkgs.vim
    ];

    xfce.excludePackages = [
      # NOTE: Needed to not conflict with dunst dbus activation because they
      # both have the same bus name
      pkgs.xfce4-notifyd
      pkgs.xfce4-volumed-pulse
    ];

  };

  programs = {
    htop.enable = true;
    hyprland.enable = true;
    kdeconnect.enable = true;
    less.enable = true;
    nh.enable = true;
    obs-studio.enable = true;
    tmux.enable = true;
    virt-manager.enable = true;
    yazi.enable = true;
    zsh.enable = true;
  };

  services = {
    automatic-timezoned.enable = true;
    blueman.enable = true;
    displayManager.sddm.enable = true;
    flatpak.enable = true;
    # guix.enable = true;
    locate.enable = true;
    thermald.enable = true;
    upower.enable = true;
    xserver.enable = true;
  };

  networking = {
    networkmanager.enable = true;
    stevenblack.enable = true;
  };

  powerManagement.enable = true;

  stylix.enable = true;

  virtualisation = {
    docker.enable = true;
    libvirtd.enable = true;
  };

  system.stateVersion = "25.05";
}
