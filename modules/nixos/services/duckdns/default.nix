{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.duckdns;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.duckdns = { };

    programs.rust-motd.settings.service_status = {
      Duckdns = config.systemd.services.duckdns.name;
      "Duckdns (timer)" = config.systemd.timers.duckdns.name;
    };
  };
}
