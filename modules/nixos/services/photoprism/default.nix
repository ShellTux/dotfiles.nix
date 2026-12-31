{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.photoprism;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.photoprism = {
      settings = {
        PHOTOPRISM_DEFAULT_LOCALE = "pt";
      };
    };

    # TODO: caddy virtualHosts, homepage-dashboard template

    programs.rust-motd.settings.service_status.Photoprism = config.systemd.services.photoprism.name;
  };
}
