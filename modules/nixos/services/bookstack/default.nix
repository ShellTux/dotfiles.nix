{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (builtins) elem;
  inherit (lib)
    mkDefault
    mkForce
    mkIf
    mkOption
    optional
    ;
  inherit (lib.types) bool;
  inherit (lib'.flake) mkDefaultRecursive;
  inherit (lib'.flake.networking) mkSiteOptions;
  inherit (lib'.flake.systemd) serviceName;

  bookstackService = config.systemd.services.phpfpm-bookstack;

  internalPort = 8101;
  fpm = config.services.phpfpm.pools.bookstack;
  siteHost = if elem "public" cfg.site.exposure then cfg.site.fqdn else cfg.site.localFqdn;

  cfg = config.services.bookstack;
in
{
  options.services.bookstack = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = bool;
      default = false;
    };

    site = mkSiteOptions {
      subdomain = "bookstack";
      inherit (config.networking) fqdnOrHostName localFqdn;
      description = "BookStack is a simple, self-hosted platform for organising and storing documentation.";
    };
  };

  config = mkIf (cfg.enable && !cfg.disableModule) {
    services.bookstack = mkDefaultRecursive {
      poolConfig = {
        catch_workers_output = true;
        inherit (cfg) group user;
        "listen.group" = cfg.site.reverse-proxy;
        "listen.owner" = cfg.site.reverse-proxy;
        "php_admin_flag[log_errors]" = true;
        "php_admin_value[error_log]" = "stderr";
        pm = "dynamic";
        "pm.max_children" = "32";
        "pm.max_requests" = "500";
        "pm.max_spare_servers" = "4";
        "pm.min_spare_servers" = "2";
        "pm.start_servers" = "2";
      };

      settings = {
        # APP_ENV = "production";
        APP_KEY_FILE = config.sops.secrets."services/bookstack/APP_KEY".path;
        APP_URL = cfg.site.href;
        DB_DATABASE = "bookstack";
        DB_HOST = "localhost";
        DB_PASSWORD_FILE = config.sops.secrets."services/bookstack/DB_PASSWORD".path;
        DB_PORT = 3306;
        DB_SOCKET = "/run/mysqld/mysqld.sock";
        DB_USERNAME = "bookstack";
      };
    };

    services = {
      nginx = mkIf (cfg.site.reverse-proxy == "nginx") {
        enable = mkDefault true;

        virtualHosts.${siteHost} = mkIf (cfg.site.reverse-proxy == "caddy") {
          listen = mkForce [
            {
              addr = "127.0.0.1";
              port = internalPort;
            }
          ];
          enableACME = mkForce false;
          forceSSL = mkForce false;
          serverAliases = optional (siteHost != cfg.site.localFqdn) cfg.site.localFqdn;
        };
      };

      caddy.virtualHosts =
        let
          bookstackCaddyConfig = ''
            root * ${cfg.package}/public

            # @cachedFiles {
            #     path *.js *.svg *.css *.woff *.eot *.ttf *.png *.gif *.ico *.jpeg *.jpg *.webp *.woff2
            # }

            # header @static {
            #   Cache-Control "public, max-age=15778463"
            #   X-Content-Type-Options nosniff
            #   X-Download-Options noopen
            #   X-Permitted-Cross-Domain-Policies none
            #   X-Robots-Tag none
            #   Referrer-Policy no-referrer
            # }

            # header @cachedFiles ?Cache-Control {$CACHE_FILES:"no-cache, public, must-revalidate, proxy-revalidate, max-age=315360000"}

            header {
                Strict-Transport-Security "max-age=31536000"
                X-Content-Type-Options "nosniff"
                X-Frame-Options "SAMEORIGIN"
                Referrer-Policy "strict-origin-when-cross-origin"
            }

            # header /upload/* Cache-Control {$CACHE_UPLOAD:"no-cache, public, must-revalidate, proxy-revalidate, max-age=315360000"}

            php_fastcgi unix/${fpm.socket}

            file_server
          '';
        in
        mkIf (cfg.site.reverse-proxy == "caddy") {
          "${cfg.site.fqdn}" = mkIf (elem "public" cfg.site.exposure) {
            extraConfig = ''
              import tls-public
              import encoding
              import coraza

              ${bookstackCaddyConfig}
            '';
          };

          "${cfg.site.localFqdn}" = mkIf (elem "local" cfg.site.exposure) {
            extraConfig = ''
              import tls-local
              import encoding

              ${bookstackCaddyConfig}
            '';
          };
        };

      homepage-dashboard.service-templates.bookstack = {
        display = "BookStack";
        inherit (cfg.site)
          href
          ping
          siteMonitor
          description
          ;
        icon = "bookstack.png";

        widget = {
          enable = mkDefault false;
          type = "customapi";
          url = "${cfg.site.href}/api/books?count=1";
          method = "GET";
          refreshInterval = 60000;
          headers.Authorization = "Token {{HOMEPAGE_VAR_BOOKSTACK_API_TOKEN_ID}}:{{HOMEPAGE_VAR_BOOKSTACK_API_SECRET}}";
          mappings = [
            {
              field = "meta.total";
              label = "Books";
              format = "number";
            }
          ];
        };
      };

      mysql = {
        enable = true;
        package = pkgs.mariadb;
        settings.mysqld.character-set-server = "utf8mb4";
        ensureDatabases = [ "bookstack" ];
        ensureUsers = [
          {
            name = "bookstack";
            ensurePermissions = {
              "bookstack.*" = "ALL PRIVILEGES";
            };
          }
        ];
      };
    };

    sops.secrets =
      let
        conf = {
          owner = "bookstack";
          group = "bookstack";
          mode = "0400";
          restartUnits = [
            bookstackService.name
            config.systemd.services."bookstack-setup".name
          ];
        };
      in
      {
        "services/bookstack/DB_PASSWORD" = conf;
        "services/bookstack/APP_KEY" = conf;
      };

    programs.rust-motd.settings.service_status.BookStack = serviceName bookstackService;
  };
}
