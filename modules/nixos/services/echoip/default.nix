{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (builtins) head;
  inherit (lib)
    literalExpression
    mkOption
    pipe
    reverseList
    split
    toInt
    types
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  port = pipe cfg.listenAddress [
    (split ":")
    reverseList
    head
    toInt
  ];

  cfg = config.services.echoip;
in
{
  options.services.echoip = {
    subdomain = mkOption {
      description = "subdomain";
      type = types.str;
      default = "echoip";
    };

    reverse-proxy.port = {
      external = mkOption {
        description = "Reverse Proxy external port";
        type = types.port;
        default = 9912;
      };

      internal = mkOption {
        description = "Reverse Proxy internal port";
        type = types.port;
        default = port;
        defaultText = literalExpression "port of services.echoip.listenAddress";
      };
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    services.echoip = {
      listenAddress = ":8183";
    };

    programs.rust-motd.settings.service_status.Echoip = config.systemd.services.echoip.name;

    networking.firewall.allowedTCPPorts = [ port ];

    # TODO: services.caddy.virtualHosts
  };
}
