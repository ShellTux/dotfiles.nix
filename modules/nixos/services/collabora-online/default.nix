{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (builtins) elem;
  inherit (lib) mkIf;
  inherit (lib'.flake) mkDefaultRecursiveIf;
  inherit (lib'.flake.networking) mkSiteOptions;

  cfg = config.services.collabora-online;
in
{
  options.services.collabora-online = {
    site = mkSiteOptions {
      subdomain = "collabora";
      inherit (config.networking) fqdnOrHostName localFqdn;
      description = "Your own private Office in the Cloud";
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    services.collabora-online = {
      settings = {

        ssl = {
          enable = false;
          termination = true;
        };

        net = {
          listen = "loopback";
          post_allow.host = [
            "127.0.0.1"
            "::1"
          ];
        };

        storage.wopi = {
          "@allow" = true;
          host = [ config.services.nextcloud.hostName ];
        };

        server_name = cfg.proxy.computedFqdn;
      };
    };

    services = {
      caddy.virtualHosts = mkIf (cfg.site.reverse-proxy == "caddy") {
        "${cfg.site.fqdn}" = mkIf (elem "public" cfg.site.exposure) {
          extraConfig = ''
            import tls-public
            import encoding
            import coraza
            import reverse-proxy 127.0.0.1:${toString cfg.port}
          '';
        };

        "${cfg.site.localFqdn}" = mkIf (elem "local" cfg.site.exposure) {
          extraConfig = ''
            import tls-local
            import encoding
            import reverse-proxy 127.0.0.1:${toString cfg.port}
          '';
        };
      };

      homepage-dashboard.service-templates.collabora = {
        display = "Collabora";
        inherit (cfg.site)
          href
          ping
          siteMonitor
          description
          ;
        icon = "collabora.png";
      };
    };

    programs.rust-motd.settings.service_status.Collabora =
      config.systemd.services.collabora-online.name;
  };
}
