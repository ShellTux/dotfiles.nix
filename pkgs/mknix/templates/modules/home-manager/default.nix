{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (lib) mkIf mkOption types;
  inherit (lib'.flake) mkDefaultRecursive;

  cfg = config.MODULE_NAME;
in
{
  options.MODULE_NAME = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = types.bool;
      default = false;
    };
  };

  config = mkIf (cfg.enable && !cfg.disableModule) {
    MODULE_NAME = mkDefaultRecursive { };
  };
}
