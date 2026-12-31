{
  config,
  lib,
  lib',
  inputs',
  ...
}:
let
  inherit (builtins) readFile;
  inherit (lib)
    getExe'
    mkEnableOption
    mkOption
    types
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;
  inherit (lib'.flake.hyprland.lua) mkBinds;

  hypr-cfg = config.wayland.windowManager.hyprland;
  cfg = hypr-cfg.pyprland;
  pypr = getExe' cfg.package "pypr";
in
{
  options.wayland.windowManager.hyprland.pyprland = {
    enable = mkEnableOption "Wether to enable pyprland";

    package = mkOption {
      description = "Which package of pyprland to use";
      type = types.package;
      default = inputs'.pyprland.packages.default;
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    assertions = [
      {
        assertion = hypr-cfg.enable == true;
        message = "Service pyprland needs hyprland to be enabled";
      }
    ];

    wayland.windowManager.hyprland = {
      exec-once = [
        "${pypr}"
      ];

      settings.bind = mkBinds {
        # Pypr
        "SUPER + Z".dsp.exec_cmd = [ "${pypr} zoom ++0.5" ];
        "SUPER + SHIFT + Z".dsp.exec_cmd = [ "${pypr} zoom" ];

        "SUPER + B".dsp.exec_cmd = [ "${pypr} toggle btop" ];
        "SUPER + E".dsp.exec_cmd = [ "${pypr} toggle yazi" ];
        "SUPER + M".dsp.exec_cmd = [ "${pypr} toggle ncmpcpp" ];
        "SUPER + R".dsp.exec_cmd = [ "${pypr} toggle htop" ];
        "SUPER + S".dsp.exec_cmd = [ "${pypr} toggle term" ];
        "SUPER + X".dsp.exec_cmd = [ "${pypr} toggle qalc" ];

        "SUPER + backslash".dsp.exec_cmd = [ "${pypr} toggle-dpms" ];

        "SUPER + SHIFT + apostrophe".dsp.exec_cmd = [ "${pypr} menu" ];
      };
    };

    xdg.configFile."pypr/config.toml".text = readFile ./pyprland.toml;
  };
}
