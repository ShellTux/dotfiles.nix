{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (pkgs) callPackage;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.networking.networkmanager;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    networking.networkmanager.dispatcherScripts =
      map
        (script: {
          source = callPackage script { };
          type = "basic";
        })
        [
          ./09-timezone
        ];
  };
}
