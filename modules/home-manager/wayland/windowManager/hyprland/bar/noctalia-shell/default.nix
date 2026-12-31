{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib) getExe;
  inherit (lib'.flake) mkDefaultRecursiveIf;
  inherit (lib'.flake.hyprland.lua) mkBinds;

  noctalia = getExe cfg.bar.noctalia;
  wofi = getExe pkgs.wofi;

  cfg = config.wayland.windowManager.hyprland;
in
{
  config = mkDefaultRecursiveIf (cfg.enable && cfg.bar.noctalia != null) {
    wayland.windowManager.hyprland = {
      exec-once = [ "${noctalia}" ];

      settings.bind = mkBinds {
        # Toggle bar
        "SUPER + SHIFT + B".dsp.exec_cmd = [
          "pkill -SIGUSR1 waybar ; ${noctalia} msg bar-toggle"
        ];
        "SUPER + P".dsp.exec_cmd = [ "${noctalia} msg panel-toggle launcher" ];
        "SUPER + SHIFT + P".dsp.exec_cmd = [ "${wofi} --allow-images --show drun" ];
        "SUPER + SHIFT + N".dsp.exec_cmd = [ "${noctalia} wallpaper-random" ];
        "SUPER + A".dsp.exec_cmd = [ "${noctalia} msg annotate" ];
      };
    };

    programs.hyprlock.enable = false;
    services.hypridle.enable = false;
  };
}
