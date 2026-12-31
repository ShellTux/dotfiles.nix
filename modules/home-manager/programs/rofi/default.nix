{
  config,
  lib',
  pkgs,
  ...
}:
let

  cfg = config.programs.rofi;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.rofi = {
      plugins = [
        pkgs.rofi-bluetooth
        pkgs.rofi-calc
        pkgs.rofi-emoji
        pkgs.rofimoji
        pkgs.rofi-mpd
        pkgs.rofi-network-manager
        pkgs.rofi-power-menu
        pkgs.rofi-rbw
        pkgs.rofi-screenshot
        pkgs.rofi-top
        pkgs.rofi-vpn
      ];
    };
  };
}
