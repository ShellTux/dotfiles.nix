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
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.jellyfin;
in
{
  options.programs.jellyfin = {
    enable = mkEnableOption "Wether to install Jellyfin Desktop";

  };

  config = mkDefaultRecursiveIf cfg.enable {
    home.packages = [
      pkgs.delfin
      pkgs.finamp
      pkgs.jellyfin-desktop
    ];
  };
}
