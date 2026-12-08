{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (builtins) elem elemAt concatStringsSep;
  inherit (lib)
    mkDefault
    mkForce
    mkIf
    mkOption
    pipe
    removeSuffix
    types
    ;
  inherit (lib'.flake.networking) mkSiteOptions;

  fpm = config.services.phpfpm.pools.grocy;
  webserver = config.services."${cfg.site.reverse-proxy}";

  cfg = config.services.grocy;
in
{
  options.services.grocy = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = types.bool;
      default = false;
    };

    user = mkOption {
      type = types.str;
      default = "grocy";
      description = "User to run Grocy's PHP-FPM pool as.";
    };

    group = mkOption {
      type = types.str;
      default = "grocy";
      description = "Group to run Grocy's PHP-FPM pool as.";
    };

    site = mkSiteOptions {
      subdomain = "grocy";
      inherit (config.networking) fqdnOrHostName localFqdn;
      description = "Grocy is a web-based self-hosted groceries and household management solution.";
    };
  };

  config = mkIf (cfg.enable && !cfg.disableModule) {
    users = {
      groups.${cfg.group}.members = [
        cfg.user
        webserver.user
      ];

      users.${cfg.user} = {
        isSystemUser = true;
        createHome = true;
        home = cfg.dataDir;
        group = mkForce cfg.group;
      };
    };

    services.grocy = {
      hostName = mkDefault config.networking.fqdnOrHostName;

      phpfpm.settings = {
        catch_workers_output = true;
        group = mkDefault cfg.group;
        "listen.group" = mkDefault cfg.site.reverse-proxy;
        "listen.owner" = mkDefault cfg.site.reverse-proxy;
        "php_admin_flag[log_errors]" = true;
        "php_admin_value[error_log]" = "stderr";
        pm = "dynamic";
        "pm.max_children" = "32";
        "pm.max_requests" = "500";
        "pm.max_spare_servers" = "4";
        "pm.min_spare_servers" = "2";
        "pm.start_servers" = "2";
        user = mkDefault cfg.user;
      };
    };

    services = {
      nginx = mkIf (cfg.site.reverse-proxy != "nginx") {
        enable = mkForce false;
        recommendedGzipSettings = true;
        recommendedOptimisation = true;
        recommendedTlsSettings = true;
        recommendedProxySettings = true;
        defaultHTTPListenPort = mkForce cfg.port;
        defaultSSLListenPort = mkForce 8443;
        defaultListenAddresses = mkForce [ "127.0.0.1" ];
      };

      caddy = mkIf (cfg.site.reverse-proxy == "caddy") {
        enable = mkDefault true;

        snippets.coraza-grocy =
          let
            rule3 =
              pipe
                [
                  920270
                  920420
                  921150
                  932125
                  932130
                  932230
                  932250
                  932270
                  932280
                  932330
                  932340
                  932370
                  932380
                  933100
                  933135
                  933180
                  933210
                  941100
                  941160
                  941310
                  942100
                  942190
                  942290
                  942540
                  942550
                  944150
                ]
                [
                  (map (n: "ctl:ruleRemoveById=${toString n}"))
                  (concatStringsSep ",")
                ];
          in
          mkDefault ''
            coraza_waf {
              load_owasp_crs

              directives `
                SecRule REQUEST_URI "@beginsWith /api/"                       "id:5000001,phase:1,pass,log,ctl:ruleRemoveById=911100"
                SecRule REQUEST_URI "@beginsWith /api/user/settings/"         "id:5000002,phase:1,pass,log,ctl:ruleRemoveById=942190"
                SecRule REQUEST_URI "@beginsWith /api/files/productpictures/" "id:5000003,phase:1,pass,log,${rule3}"

                Include @coraza.conf-recommended
                Include @crs-setup.conf.example
                Include @owasp_crs/*.conf

                SecRuleEngine On
              `
            }
          '';

        virtualHosts =
          let
            grocyCaddyConfig = ''
              root * ${cfg.package}/public

              @static {
                path *.css *.js *.ttf *.woff *.woff2 *.png *.jpg *.jpeg *.svg
                file
              }

              header @static {
                Cache-Control "public, max-age=15778463"
                X-Content-Type-Options nosniff
                X-Download-Options noopen
                X-Permitted-Cross-Domain-Policies none
                X-Robots-Tag none
                Referrer-Policy no-referrer
              }

              php_fastcgi unix/${fpm.socket}

              file_server
            '';
          in
          mkIf (cfg.site.reverse-proxy == "caddy") {
            "${cfg.site.fqdn}" = mkIf (elem "public" cfg.site.exposure) {
              extraConfig = ''
                import tls-public
                import encoding
                import coraza-grocy

                ${grocyCaddyConfig}
              '';
            };

            "${cfg.site.localFqdn}" = mkIf (elem "local" cfg.site.exposure) {
              extraConfig = ''
                import tls-local
                import encoding

                ${grocyCaddyConfig}
              '';
            };
          };
      };

      homepage-dashboard.service-templates.grocy = {
        display = "Grocy";
        inherit (cfg.site)
          href
          ping
          siteMonitor
          description
          ;
        icon = "grocy.png";

        widget = {
          enable = mkDefault false;
          url = cfg.site.href;
          key = "{{HOMEPAGE_VAR_GROCY_KEY}}";
          refreshInterval = 60000;
          headers.GROCY-API-KEY = "{{HOMEPAGE_VAR_GROCY_KEY}}";
        }
        // elemAt [
          # 1. Stock health - four counts from a single call.
          {
            type = "customapi";
            url = "${cfg.site.href}/api/stock/volatile";
            method = "GET";
            mappings = [
              {
                field = "overdue_products";
                label = "Overdue";
                format = "size";
              }
              {
                field = "due_products";
                label = "Due soon";
                format = "size";
              }
              {
                field = "expired_products";
                label = "Expired";
                format = "size";
              }
              {
                field = "missing_products";
                label = "Missing";
                format = "size";
              }
            ];
          }

          # 2. The five most overdue chores, as a list.
          {
            type = "customapi";
            url = "${cfg.site.href}/api/chores?order=next_estimated_execution_time&limit=5";
            method = "GET";
            display = "dynamic-list";
            headers.GROCY-API-KEY = "{{HOMEPAGE_VAR_GROCY_KEY}}";
            mappings = [
              {
                name = "chore_name";
                label = "next_estimated_execution_time";
                format = "relativeDate";
                limit = 5;
              }
            ];
          }
        ] 0;
      };
    };

    programs.rust-motd.settings.service_status.Grocy =
      removeSuffix ".service" config.systemd.services.phpfpm-grocy.name;
  };
}
