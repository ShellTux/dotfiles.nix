{
  config,
  lib,
  ...
}:
let
  inherit (lib)
    mkIf
    mkOption
    removeSuffix
    types
    ;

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

    programs.rust-motd.settings.service_status.Duckdns =
      removeSuffix ".service" config.systemd.services.duckdns.name;
  };
}
