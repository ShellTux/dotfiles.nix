{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;
  inherit (lib'.flake.hyprland.lua) mkExecOnce mkLuaCall;

  cfg = config.wayland.windowManager.hyprland;
in
{
  config.wayland.windowManager.hyprland.settings = mkDefaultRecursiveIf cfg.enable {
    on = map mkLuaCall [
      [
        "window.open"
        ./window.open.lua
      ]
      [
        "hyprland.start"
        (mkExecOnce cfg.exec-once)
      ]
      [
        "window.title"
        ./bitwarden-window.title.lua
      ]
    ];
  };
}
