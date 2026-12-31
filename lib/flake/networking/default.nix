{ lib, ... }:
let
  inherit (builtins)
    elem
    fromJSON
    head
    match
    tail
    ;
  inherit (lib)
    literalExpression
    mkOption
    pipe
    types
    ;
in
{
  mkSiteOptions =
    {
      fqdnOrHostName,
      localFqdn,
      subdomain,
      reverse-proxy ? "caddy",
      description,
    }:
    mkOption {
      description = "Web site settings of the service.";
      type = types.submodule (
        { config, ... }: {
          options = {
            exposure = mkOption {
              description = "Where the site is reachable from: the local network, the public internet, or both.";
              type = types.listOf (
                types.enum [
                  "local"
                  "public"
                ]
              );
              default = [ ];
              example = [
                "public"
                "local"
              ];
            };

            description = mkOption {
              description = "Short description of the service.";
              type = types.str;
              default = description;
            };

            reverse-proxy = mkOption {
              description = "Reverse proxy that serves the site.";
              type = types.enum [
                "caddy"
                "nginx"
                "custom"
              ];
              default = reverse-proxy;
            };

            autheliaEnabled = mkOption {
              description = "Whether to protect the site with Authelia.";
              type = types.bool;
              default = false;
            };

            subdomain = mkOption {
              description = "Subdomain under which the site is served.";
              type = types.nullOr types.str;
              default = subdomain;
            };

            domain = mkOption {
              internal = true;
              type = types.str;
              default = "${config.subdomain}.${fqdnOrHostName}";
              defaultText = literalExpression "<subdomain>.<fqdnOrHostName>";
            };

            fqdn = mkOption {
              internal = true;
              type = types.str;
              default = "${config.subdomain}.${fqdnOrHostName}";
              defaultText = literalExpression "<subdomain>.<fqdnOrHostName>";
            };

            localFqdn = mkOption {
              internal = true;
              type = types.str;
              default = "${config.subdomain}.${localFqdn}";
              defaultText = literalExpression "<subdomain>.<localFqdn>";
            };

            href = mkOption {
              internal = true;
              type = types.str;
              default =
                if elem "public" config.exposure then "https://${config.fqdn}" else "https://${config.localFqdn}";
              defaultText = literalExpression "URL built from fqdn or localFqdn";
            };

            siteMonitor = mkOption {
              description = "URL used to monitor the availability of the site.";
              type = types.nullOr types.str;
              default = config.href;
              defaultText = literalExpression "href";
            };

            ping = mkOption {
              description = "URL used to ping the site.";
              type = types.nullOr types.str;
              default = config.href;
              defaultText = literalExpression "href";
            };
          };
        }
      );
    };

  portFromAddress =
    address:
    pipe address [
      (match "(\\[::\]|[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}):([0-9]+)")
      tail
      head
      fromJSON
    ];
}
