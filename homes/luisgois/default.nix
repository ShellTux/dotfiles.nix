{ self', pkgs, ... }:
{
  imports = [
    ./config
  ];

  home = {
    username = "luisgois";

    packages = [
      pkgs.android-file-transfer
      pkgs.ani-cli
      pkgs.anki
      pkgs.autenticacao-gov-pt-bin
      pkgs.bc
      pkgs.bitwarden-desktop
      pkgs.calcurse
      pkgs.curl
      pkgs.drawio
      pkgs.dua
      pkgs.easyeffects
      pkgs.fselect
      pkgs.gimp3-with-plugins
      pkgs.gocryptfs
      pkgs.gtkhash
      pkgs.kdePackages.dolphin
      pkgs.libqalculate
      pkgs.libreoffice
      pkgs.mediainfo
      pkgs.mediainfo-gui
      pkgs.nemo-with-extensions
      pkgs.opencode
      pkgs.procs
      pkgs.progress
      pkgs.qbittorrent
      pkgs.qiv
      pkgs.qrrs
      pkgs.ripgrep
      pkgs.ripgrep-all
      pkgs.rmpc
      pkgs.rsync
      pkgs.sl
      pkgs.speedtest-cli
      pkgs.supersonic
      pkgs.tealdeer
      pkgs.tor-browser
      pkgs.trilium-desktop
      pkgs.unar
      pkgs.vimv
      pkgs.virt-viewer
      pkgs.wl-clipboard
      pkgs.xdg-ninja
    ]
    ++ [
      self'.packages.brightness
      self'.packages.help
      self'.packages.ipa
      self'.packages.mkshellnix
      self'.packages.mktouch
      self'.packages.mounts
      # self'.packages.mpd-notification
      self'.packages.nix-out-paths
      self'.packages.notify-music
      self'.packages.open
      self'.packages.pipepass
      self'.packages.repl
      self'.packages.swap
      self'.packages.umounts
      self'.packages.vman
      self'.packages.volume
      self'.packages.walld
      self'.packages.wclip
    ];
  };

  flake = {
    nixvim.enable = true;

    wrappers = {
      bat.enable = true;
      btop.enable = true;
      eza.enable = true;
      fastfetch.enable = true;
      fd.enable = true;
      git.enable = true;
      htop.enable = true;
      imv.enable = true;
      kitty.enable = true;
      mpv.enable = true;
      vim.enable = true;
      yazi.enable = true;
      yt-dlp.enable = true;
      zathura.enable = true;
    };
  };

  programs = {
    bash.enable = true;
    brave.enable = true;
    direnv.enable = true;
    emacs.enable = true;
    ffmpeg.enable = true;
    floorp.enable = true;
    fzf.enable = true;
    ghostty.enable = true;
    jellyfin.enable = true;
    joplin-desktop.enable = true;
    jq.enable = true;
    ncmpcpp.enable = true;
    neovide.enable = true;
    newsboat.enable = true;
    nh.enable = true;
    nix-index-database.comma.enable = true;
    nix-index.enable = true;
    nix-search-tv.enable = true;
    nix-your-shell.enable = true;
    nushell.enable = true;
    oh-my-posh.enable = true;
    onlyoffice.enable = true;
    rofi.enable = true;
    ssh.enable = true;
    tealdeer.enable = true;
    thunar.enable = true;
    thunderbird.enable = true;
    tmux.enable = true;
    translate-shell.enable = true;
    wezterm.enable = true;
    xournalpp.enable = true;
    zsh.enable = true;
  };

  services = {
    easyeffects.enable = true;
    emacs.enable = true;
    gammastep.enable = true;
    jellyfin-mpv-shim.enable = true;
    kdeconnect.enable = true;
    mpd.enable = true;
    mpd-mpris.enable = true;
    mpd-notification.enable = true;
    poweralertd.enable = true;
    ssh-agent.enable = true;
  };

  xdg.enable = true;

  stylix.enable = true;

  wayland.windowManager = {
    hyprland = {
      enable = true;
      pyprland.enable = true;
      bar.noctalia = self'.packages.noctalia;
    };
  };

  sops.defaultSopsFile = ./secrets.yaml;

  programs.home-manager.enable = true;
}
