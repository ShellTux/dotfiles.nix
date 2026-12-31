{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib)
    mkOption
    mkEnableOption
    literalExpression
    ;
  inherit (lib.types) listOf package;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.thunar;
in
{
  options.programs.thunar = {
    enable = mkEnableOption "Wether to install thunar";

    plugins = mkOption {
      default = [
        pkgs.xfce4-exo
        pkgs.thunar-archive-plugin
        pkgs.thunar-media-tags-plugin
        pkgs.thunar-vcs-plugin
        pkgs.thunar-volman
        pkgs.tumbler
      ];
      type = listOf package;
      description = "List of thunar plugins to install.";
      example = literalExpression "with pkgs.xfce; [ thunar-archive-plugin thunar-volman ]";
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    home.packages = [
      pkgs.ffmpegthumbnailer
      (pkgs.thunar.override {
        thunarPlugins = cfg.plugins;
      })
    ];

    xdg.mimeApps.defaultApplications."inode/directory" = [ "thunar.desktop" ];
  };
}
