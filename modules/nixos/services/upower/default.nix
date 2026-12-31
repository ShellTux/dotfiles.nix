{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.upower;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.upower = {
      percentageAction = 15;
      percentageCritical = 20;
      percentageLow = 25;
    };

    programs.rust-motd.settings.service_status.Upower = "upower";
  };
}
