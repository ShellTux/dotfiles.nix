{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.security.doas;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    security.doas = { };
  };
}
