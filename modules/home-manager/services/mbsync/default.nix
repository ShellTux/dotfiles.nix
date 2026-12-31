{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.mbsync;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.mbsync = { };
  };
}
