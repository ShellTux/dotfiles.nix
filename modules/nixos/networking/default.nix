{
  config,
  lib,
  ...
}:
let
  inherit (lib) literalExpression mkOption types;

  cfg = config.networking;
in
{
  imports = [
    ./networkmanager
    ./stevenblack
    ./wireguard
  ];

  options.networking = {
    localFqdn = mkOption {
      description = "Fully qualified domain name of this machine on the local network.";
      type = types.nullOr types.str;
      default = null;
    };

    naming = {
      domain = mkOption {
        description = "The root domain name used to access services from the public internet. If null, external public access features will be disabled.";
        type = types.nullOr types.str;
        default = null;
        example = "duckdns.org";
      };

      localDomain = mkOption {
        description = "The local domain name used for internal network routing. Defaults to using the system's hostname under the '.home' local top-level domain.";
        type = types.nullOr types.str;
        default = "home";
        example = "local";
      };

      localHostName = mkOption {
        description = "The hostname used exclusively within the local network. Useful if you want the machine to present a different identity internally than its public one.";
        type = types.str;
        default = cfg.hostName;
        defaultText = literalExpression "config.networking.hostName";
        example = "nas-local";
      };

      hostName = mkOption {
        description = "The primary hostname of the server, used for both public identification and system naming configurations.";
        type = types.str;
        default = cfg.hostName;
        defaultText = literalExpression "config.networking.hostName";
        example = "webserver";
      };

      localfqdn = mkOption {
        internal = true;
        description = "Internal read-only option that computes the Fully Qualified Domain Name for the local network by joining localHostName and localDomain.";
        type = types.str;
        default = "${cfg.naming.localHostName}.${cfg.naming.localDomain}";
      };

      fqdn = mkOption {
        internal = true;
        description = "Internal read-only option that computes the public Fully Qualified Domain Name by joining hostName and domain (if defined).";
        type = types.nullOr types.str;
        default = if cfg.naming.domain != null then "${cfg.naming.hostName}.${cfg.naming.domain}" else null;
      };

      isPublic = mkOption {
        internal = true;
        default = cfg.naming.domain != null;
      };
    };
  };
}
