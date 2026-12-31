{
  self',
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (builtins) filter;
  inherit (lib) mkOption optional types;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.wayland.windowManager.hyprland;
in
{
  imports = [
    ./bar
    ./pyprland
    ./settings
    ./systemd
  ];

  options.wayland.windowManager.hyprland = {
    extraPackages = mkOption {
      description = "Useful extra packages to install along side with hyprland";
      type = types.listOf types.package;
      default = [
        # self'.packages.kitty
        pkgs.libnotify
        pkgs.pavucontrol
        pkgs.pwvucontrol
        pkgs.qpwgraph
        pkgs.wofi
      ]
      ++ [
        # Pyprland
        self'.packages.btop
        self'.packages.htop
        pkgs.hyprpicker
        pkgs.hyprshot
        pkgs.libqalculate
        pkgs.pyprland
        pkgs.satty
      ]
      ++ optional (!config.programs.yazi.enable) self'.packages.yazi
      ++ [
        self'.packages.ncmpcpp
        self'.packages.brightness
        self'.packages.volume
      ];
      example = [ ];
    };

    bar = {
      waybar = mkOption {
        description = "Which waybar package to use. (Leave null to disable)";
        type = types.nullOr types.package;
        default = null;
        example = pkgs.waybar;
      };

      noctalia = mkOption {
        description = "Which noctalia-shell package to use. (Leave null to disable)";
        type = types.nullOr types.package;
        default = null;
        example = pkgs.noctalia;
      };
    };

    exec-once = mkOption {
      type = types.listOf types.str;
      default = [ ];
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    wayland.windowManager.hyprland = {
      xwayland.enable = true;
    };

    home.packages = filter (pkg: pkg != null) (
      cfg.extraPackages
      ++ [
        cfg.bar.noctalia
        cfg.bar.waybar
      ]
    );
  };
}
