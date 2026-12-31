{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.nushell;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.nushell = {
      plugins = [
        pkgs.nushellPlugins.formats
        pkgs.nushellPlugins.gstat
        pkgs.nushellPlugins.polars
        pkgs.nushellPlugins.query
      ];

      settings = {

      };
    };
  };
}
