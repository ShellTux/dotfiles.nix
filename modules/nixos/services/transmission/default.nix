{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.transmission;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.transmission = { };
  };
}
