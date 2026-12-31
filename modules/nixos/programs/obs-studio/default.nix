{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.obs-studio;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.obs-studio = {
      # enableVirtualCamera = true; # FIXME: disable to fix NixOS/nixpkgs#576406
      plugins = [
        # pkgs.obs-studio-plugins.advanced-scene-switcher
        pkgs.obs-studio-plugins.droidcam-obs
        pkgs.obs-studio-plugins.input-overlay
        # pkgs.obs-studio-plugins.obs-advanced-masks
        pkgs.obs-studio-plugins.obs-backgroundremoval
        # pkgs.obs-studio-plugins.obs-browser-transition
        # pkgs.obs-studio-plugins.obs-color-monitor
        # pkgs.obs-studio-plugins.obs-command-source
        # pkgs.obs-studio-plugins.obs-composite-blur
        # pkgs.obs-studio-plugins.obs-dir-watch-media
        # pkgs.obs-studio-plugins.obs-dvd-screensaver
        # pkgs.obs-studio-plugins.obs-freeze-filter
        # pkgs.obs-studio-plugins.obs-gstreamer
        # pkgs.obs-studio-plugins.obs-livesplit-one
        # pkgs.obs-studio-plugins.obs-markdown
        # pkgs.obs-studio-plugins.obs-media-controls
        # pkgs.obs-studio-plugins.obs-multi-rtmp
        # pkgs.obs-studio-plugins.obs-mute-filter
        # pkgs.obs-studio-plugins.obs-noise # FIX: Failed to build
        pkgs.obs-studio-plugins.obs-pipewire-audio-capture
        # pkgs.obs-studio-plugins.obs-recursion-effect
        # pkgs.obs-studio-plugins.obs-retro-effects
        # pkgs.obs-studio-plugins.obs-rgb-levels
        # pkgs.obs-studio-plugins.obs-scene-as-transition
        # pkgs.obs-studio-plugins.obs-source-record
        # pkgs.obs-studio-plugins.obs-teleport
        # pkgs.obs-studio-plugins.obs-transition-table
        # pkgs.obs-studio-plugins.obs-urlsource
        pkgs.obs-studio-plugins.obs-vaapi
        # pkgs.obs-studio-plugins.obs-vertical-canvas
        pkgs.obs-studio-plugins.obs-vkcapture
        # pkgs.obs-studio-plugins.obs-vnc
        pkgs.obs-studio-plugins.waveform
        pkgs.obs-studio-plugins.wlrobs
      ];
    };
  };
}
