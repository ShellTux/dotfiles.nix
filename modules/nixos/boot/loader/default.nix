{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (lib) mkOption mkIf types;
  inherit (lib'.flake) mkDefaultRecursive;

  cfg = config.boot.loader;
in
{
  imports = [
    ./grub
  ];

  options.boot.loader = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = types.bool;
      default = false;
    };
  };

  config = mkIf (!cfg.disableModule) {
    boot.loader = mkDefaultRecursive {
      timeout = 10;
    };
  };
}
