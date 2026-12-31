{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (pkgs.nixos-artwork) wallpapers;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  themes.sddm-lain-wired-theme = pkgs.callPackage ./sddm-lain-wired-theme.nix { };
  custom-elegant-sddm = pkgs.elegant-sddm.override {
    themeConfig.General.background = "${wallpapers.simple-dark-gray-bottom.gnomeFilePath}";
  };

  cfg = config.services.displayManager;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.displayManager = {
      sddm = {
        autoNumlock = true;
        extraPackages = [
          pkgs.kdePackages.qtmultimedia
          pkgs.kdePackages.qtsvg
          pkgs.kdePackages.qtvirtualkeyboard
          custom-elegant-sddm
        ];
        wayland.enable = true;
      };
    };

    environment.systemPackages = [
      themes.sddm-lain-wired-theme
      custom-elegant-sddm
    ];

    # NOTE: To prevent getting stuck at shutdown
    systemd.settings.Manager.DefaultTimeoutStopSec = "10s";
  };
}
