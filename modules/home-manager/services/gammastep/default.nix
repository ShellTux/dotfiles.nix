{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.gammastep;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.gammastep = {
      dawnTime = "6:00-7:45";
      duskTime = "18:35-20:15";
      provider = "manual";
      tray = true;
    };
  };
}
