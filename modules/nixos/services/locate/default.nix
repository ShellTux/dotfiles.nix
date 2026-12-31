{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib) mkOption types;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.locate;
in
{
  options.services.locate = {
    # TODO: append to default prunePaths
    extraPrunePaths = mkOption {
      description = "Extra paths to prune from locate.";
      type = types.listOf types.str;
      default = [ ];
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    services.locate = {
      package = pkgs.plocate;
      prunePaths = [
        "/tmp"
        "/var/tmp"
        "/var/cache"
        "/var/lock"
        "/var/run"
        "/var/spool"
        "/nix/store"
        "/nix/var/log/nix"
      ]
      ++ cfg.extraPrunePaths;
    };
  };
}
