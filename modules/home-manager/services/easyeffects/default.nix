{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.easyeffects;
in
{
  imports = [
    ./extraPresets
  ];

  config = mkDefaultRecursiveIf cfg.enable {
    dconf.enable = true;
  };
}
