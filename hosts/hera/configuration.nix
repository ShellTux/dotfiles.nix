{
  self,
  self',
  lib,
  pkgs,
  ...
}:
{
  imports = [ ./config ];

  # Use the systemd-boot EFI boot loader.
  boot = {
    loader = {
      systemd-boot.enable = false;
      grub.enable = true;
    };
    plymouth.enable = true;
  };

  networking = {
    networkmanager.enable = true;
    stevenblack.enable = true;
  };

  time.timeZone = "Europe/Lisbon";

  i18n = {
    defaultLocale = "pt_PT.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "pt_PT.UTF-8";
      LC_IDENTIFICATION = "pt_PT.UTF-8";
      LC_MEASUREMENT = "pt_PT.UTF-8";
      LC_MONETARY = "pt_PT.UTF-8";
      LC_NAME = "pt_PT.UTF-8";
      LC_NUMERIC = "pt_PT.UTF-8";
      LC_PAPER = "pt_PT.UTF-8";
      LC_TELEPHONE = "pt_PT.UTF-8";
      LC_TIME = "pt_PT.UTF-8";
    };
  };

  programs = {
    firefox.enable = true;
    vim.enable = true;
    virt-manager.enable = true;
    zsh.enable = true;
  };

  console = {
    packages = [ pkgs.terminus_font ];
    font = "ter-224b";
    keyMap = lib.mkForce "pt-latin1";
    useXkbConfig = true; # use xkb.options in tty.
  };

  services = {
    blueman.enable = true;
    desktopManager.plasma6.enable = true;
    displayManager.sddm.enable = true;
    libinput.enable = true;
    locate.enable = true;
    pipewire.enable = true;
    printing.enable = true;
    pulseaudio.enable = false;
    xserver.enable = true;
  };

  security = {
    rtkit.enable = true;
  };

  users.users = {
    luisgois = { };
  };

  hardware = {
    bluetooth.enable = true;
  };

  home-manager.users = {
    luisgois = _: { imports = [ "${self}/homes/luisgois" ]; };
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
      pkgs.gparted
      pkgs.htop
      pkgs.lolcat
      pkgs.tldr
      pkgs.tmux
      pkgs.vim
      pkgs.wget
    ]
    ++ [
      self'.packages.kde-scratchpad
    ];
  };

  virtualisation.libvirtd.enable = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?
}
