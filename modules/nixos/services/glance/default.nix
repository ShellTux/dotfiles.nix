{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.glance;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.glance = { };
  };
}
