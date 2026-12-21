{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (lib)
    mkIf
    mkOption
    types
    ;
  inherit (lib'.flake.systemd) serviceName;

  cfg = config.services.duckdns;
in
{
  options.services.duckdns = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = types.bool;
      default = false;
    };
  };

  config = mkIf (cfg.enable && !cfg.disableModule) {
    services.duckdns = { };

    programs.rust-motd.settings.service_status.Duckdns = serviceName config.systemd.services.duckdns;
  };
}
