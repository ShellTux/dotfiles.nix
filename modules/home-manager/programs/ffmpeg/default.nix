{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkOption
    types
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.ffmpeg;
in
{
  options.programs.ffmpeg = {
    enable = mkEnableOption "Wether to enable ffmpeg";

    package = mkOption {
      type = types.package;
      default = pkgs.ffmpeg;
      example = pkgs.ffmpeg-full;
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    programs.ffmpeg = { };

    home = {
      packages = [ cfg.package ];
      shellAliases.ffmpeg-stat = "ffmpeg -loglevel warning -stats";
    };
  };
}
