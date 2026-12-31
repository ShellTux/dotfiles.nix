{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.printing;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.printing = {
      drivers = [ pkgs.brlaser ];
    };

    environment.systemPackages = [ pkgs.system-config-printer ];
  };
}
