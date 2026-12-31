{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.prometheus;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.prometheus = {
      listenAddress = "127.0.0.1";
    };

    programs.rust-motd.settings.service_status.Prometheus = config.systemd.services.prometheus.name;
  };
}
