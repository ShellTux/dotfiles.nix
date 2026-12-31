{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (lib) literalExpression mkOption types;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.changedetection-io;
in
{
  options.services.changedetection-io = {
    subdomain = mkOption {
      description = "subdomain";
      type = types.str;
      default = "changedetection";
    };

    reverse-proxy.port = {
      external = mkOption {
        description = "Reverse Proxy external port";
        type = types.port;
        default = 9913;
      };

      internal = mkOption {
        description = "Reverse Proxy internal port";
        type = types.port;
        default = cfg.port;
        defaultText = literalExpression "config.services.changedetection-io.port";
      };
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    services.changedetection-io = { };

    # TODO: caddy virtualHosts, homepage-dashboard template

    programs.rust-motd.settings.service_status.ChangeDetectionIO =
      config.systemd.services.changedetection-io.name;
  };
}
