{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib)
    getExe
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;
  inherit (pkgs) callPackage;

  script = getExe (callPackage ./script { });

  cfg = config.services.wpaperd;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.wpaperd = {
      settings = {
        default = {
          duration = "15m";
          exec = script;
          mode = "center";
          sorting = "random";
          transition-time = 1500;
        };

        any.path = "~/Wallpapers/static";
      };
    };
  };
}
