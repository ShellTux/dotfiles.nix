{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.dashy;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.dashy = { };
  };
}
