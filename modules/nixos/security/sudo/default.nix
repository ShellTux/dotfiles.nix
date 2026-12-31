{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.security.sudo;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    security.sudo = { };
  };
}
