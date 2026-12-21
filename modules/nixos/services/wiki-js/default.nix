{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (builtins) elem;
  inherit (lib)
    mkIf
    mkOption
    types
    ;
  inherit (lib'.flake) mkDefaultRecursive;
  inherit (lib'.flake.networking) mkSiteOptions;
  inherit (lib'.flake.systemd) serviceName;

  cfg = config.services.wiki-js;

  inherit (cfg.settings.db) db user;
in
{
  options.services.wiki-js = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = types.bool;
      default = false;
    };

    site = mkSiteOptions {
      subdomain = "wikijs";
      inherit (config.networking) fqdnOrHostName localFqdn;
      description = "Wiki.js documentation platform.";
    };
  };

  config = mkIf (cfg.enable && !cfg.disableModule) {
    services.wiki-js = mkDefaultRecursive {
      settings = {
        bindIP = "127.0.0.1";
        port = 45226;
        db = {
          db = "wiki-js";
          host = "/run/postgresql";
          type = "postgres";
          user = "wiki-js";
        };
      };
    };

    services = {
      postgresql = {
        enable = true;
        ensureDatabases = [ db ];
        ensureUsers = [
          {
            name = user;
            ensureDBOwnership = true;
          }
        ];
      };

      caddy.virtualHosts = mkIf (cfg.site.reverse-proxy == "caddy") {
        "${cfg.site.fqdn}" = mkIf (elem "public" cfg.site.exposure) {
          extraConfig = ''
            import tls-public
            import encoding
            import coraza
            import reverse-proxy 127.0.0.1:${toString cfg.settings.port}
          '';
        };

        "${cfg.site.localFqdn}" = mkIf (elem "local" cfg.site.exposure) {
          extraConfig = ''
            import tls-local
            import encoding
            import reverse-proxy 127.0.0.1:${toString cfg.settings.port}
          '';
        };
      };
    };

    # WARNING: make sure postgresql is the same db type as wiki-js config
    systemd.services.wiki-js = {
      requires = [ "postgresql.service" ];
      after = [ "postgresql.service" ];
    };

    programs.rust-motd.settings.service_status.WikiJS = serviceName config.systemd.services.wiki-js;
  };
}
