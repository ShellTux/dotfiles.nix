{ config, lib', ... }:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.wayland.windowManager.hyprland;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    wayland.windowManager.hyprland.settings.workspace_rule = [
      {
        workspace = "10";
        monitor = 1;
        default = true;
      }
    ];
  };
}
