{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib) mkOption mkIf mkDefault;
  inherit (lib.types) bool;
  inherit (lib'.flake) mkDefaultRecursive;

  cfg = config.services.jellyfin-mpv-shim;
in
{
  options.services.jellyfin-mpv-shim = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = bool;
      default = false;
    };
  };

  config = mkIf (cfg.enable && !cfg.disableModule) {
    services.jellyfin-mpv-shim = {
      settings = mkDefaultRecursive {
        allow_transcode_to_h265 = false;
        always_transcode = false;
        audio_output = "hdmi";
        auto_download_enable = true;
        auto_download_next_up_limit = 3;
        auto_play = true;
        fullscreen = true;
        player_name = "mpv-shim";
        scroll_mode = "aligned";
        scroll_wheel_pixels = 20;
      };

      mpvConfig = mkDefault config.programs.mpv.config;
    };

    home.packages = [ pkgs.jellyfin-mpv-shim ];
  };
}
