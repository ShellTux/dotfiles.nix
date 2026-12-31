{
  self',
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (builtins) readFile;
  inherit (lib) mkOption mkDefault types;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.mpd;
in
{
  options.services.mpd = {
    extraPackagesToInstall = mkOption {
      description = "Extra packages to install alongside enabling mpd service";
      type = types.listOf types.package;
      default = [
        self'.packages.notify-music
        pkgs.mpc
        pkgs.playerctl
        pkgs.rmpc
      ];
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    services.mpd = mkDefault {
      network.startWhenNeeded = true;

      extraConfig = readFile ./extraConfig.conf;
      playlistDirectory = "${config.services.mpd.musicDirectory}/.mpd_playlists";
    };

    home.packages = cfg.extraPackagesToInstall;
  };
}
