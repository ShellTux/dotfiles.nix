{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.kdeconnect;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.kdeconnect = {
      indicator = true;
    };
  };
}
