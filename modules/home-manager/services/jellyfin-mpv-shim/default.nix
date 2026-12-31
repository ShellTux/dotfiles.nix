{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.jellyfin-mpv-shim;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.jellyfin-mpv-shim = {
      settings = {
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

      mpvConfig = config.programs.mpv.config;
    };

    home.packages = [ pkgs.jellyfin-mpv-shim ];
  };
}
