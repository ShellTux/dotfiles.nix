{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (builtins)
    concatStringsSep
    elem
    elemAt
    ;
  inherit (lib)
    boolToString
    filterAttrs
    flatten
    mapAttrs'
    mapAttrsToList
    mkDefault
    mkIf
    mkMerge
    mkOption
    nameValuePair
    pipe
    range
    removeSuffix
    replaceStrings
    toUpper
    types
    ;
  inherit (lib'.flake.networking) mkSiteOptions;
  inherit (config.networking) fqdnOrHostName localFqdn;

  cfg = config.services.grocy;

  enabledInstances = filterAttrs (_: instance: instance.enable) cfg.instances;
  homepageInstances = filterAttrs (_: instance: instance.homepage.enable) enabledInstances;
  webserverUser = config.services.caddy.user;
in
{
  # Grocy has no multi-household support, so every household is its own
  # instance. The upstream module is singleton-only; we leave it imported for
  # its option definitions but keep its `enable` off and own the plumbing.
  options.services.grocy = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = types.bool;
      default = false;
    };

    instances = mkOption {
      description = "Grocy instances, one per household.";
      default = { };
      type = types.attrsOf (
        types.submodule (
          { name, ... }:
          {
            options = {
              enable = mkOption {
                type = types.bool;
                default = true;
                description = "Whether to enable this Grocy instance.";
              };

              user = mkOption {
                type = types.str;
                default = "grocy-${name}";
                description = "User to run this instance's PHP-FPM pool as.";
              };

              group = mkOption {
                type = types.str;
                default = "grocy-${name}";
                description = "Group to run this instance's PHP-FPM pool as.";
              };

              dataDir = mkOption {
                type = types.str;
                default = "/var/lib/grocy-${name}";
                description = "Directory holding this instance's database and storage.";
              };

              package = mkOption {
                type = types.package;
                default = cfg.package;
                description = "Grocy package used by this instance.";
              };

              settings = mkOption {
                type = types.submodule {
                  options = {
                    culture = mkOption {
                      type = types.enum [
                        "bg_BG"
                        "ca"
                        "cs"
                        "da"
                        "de"
                        "el_GR"
                        "en"
                        "en_GB"
                        "es"
                        "et_EE"
                        "fi"
                        "fr"
                        "he_IL"
                        "hu"
                        "it"
                        "ja"
                        "ko_KR"
                        "lt"
                        "nl"
                        "no"
                        "pl"
                        "pt_BR"
                        "pt_PT"
                        "ro_RO"
                        "ru"
                        "sk_SK"
                        "sl"
                        "sv_SE"
                        "ta"
                        "tr"
                        "uk"
                        "zh_CN"
                        "zh_TW"
                      ];
                      default = "en";
                      description = "Display language of the frontend.";
                    };

                    currency = mkOption {
                      type = types.str;
                      default = "USD";
                      description = "ISO 4217 code for the currency to display.";
                    };

                    calendar = {
                      showWeekNumber = mkOption {
                        type = types.bool;
                        default = true;
                        description = "Show the number of the weeks in the calendar views.";
                      };

                      firstDayOfWeek = mkOption {
                        type = types.nullOr (types.enum (range 0 6));
                        default = null;
                        description = "Which day of the week (0=Sunday, 1=Monday etc.) should be the first day.";
                      };
                    };

                    entryPage = mkOption {
                      type = types.enum [
                        "stock"
                        "shoppinglist"
                        "recipes"
                        "chores"
                        "tasks"
                        "batteries"
                        "equipment"
                        "calendar"
                        "mealplan"
                      ];
                      default = "stock";
                      description = "Custom homepage for this instance.";
                    };
                  };
                };
                default = { };
              };

              extraConfig = mkOption {
                type = types.lines;
                default = "";
                description = "Extra lines appended verbatim to this instance's config.php.";
              };

              site = mkSiteOptions {
                subdomain = "grocy-${name}";
                inherit fqdnOrHostName localFqdn;
                description = "Grocy instance for ${name}.";
              };

              homepage = {
                enable = mkOption {
                  type = types.bool;
                  default = true;
                  description = "Whether to add this instance to the Homepage dashboard.";
                };

                templateName = mkOption {
                  type = types.str;
                  default = "grocy-${name}";
                  description = "Homepage service template name.";
                };

                display = mkOption {
                  type = types.str;
                  default = "Grocy (${name})";
                  description = "Human-readable name used by Homepage and the MOTD.";
                };

                apiKeyVariable = mkOption {
                  type = types.str;
                  default = "HOMEPAGE_VAR_GROCY_${toUpper (replaceStrings [ "-" ] [ "_" ] name)}_KEY";
                  description = "Environment variable holding this instance's Grocy API key.";
                };
              };
            };
          }
        )
      );
    };
  };

  config = mkMerge [
    (mkIf (!cfg.disableModule) {
      assertions = [
        {
          assertion = !(cfg.enable && cfg.instances != { });
          message = "services.grocy.enable (the upstream singleton) and services.grocy.instances are mutually exclusive.";
        }
      ];
    })

    (mkIf (!cfg.disableModule && enabledInstances != { }) {
      assertions = mapAttrsToList (name: instance: {
        assertion = instance.site.reverse-proxy == "caddy";
        message = "services.grocy.instances.${name}: only the caddy reverse proxy is supported.";
      }) enabledInstances;

      users = {
        users = mapAttrs' (
          _: instance:
          nameValuePair instance.user {
            isSystemUser = true;
            createHome = true;
            home = instance.dataDir;
            inherit (instance) group;
          }
        ) enabledInstances;

        groups = mapAttrs' (
          _: instance:
          nameValuePair instance.group {
            members = [
              instance.user
              webserverUser
            ];
          }
        ) enabledInstances;
      };

      environment.etc = mapAttrs' (
        name: instance:
        nameValuePair "grocy-${name}/config.php" {
          text = ''
            <?php
            Setting('CULTURE', '${instance.settings.culture}');
            Setting('CURRENCY', '${instance.settings.currency}');
            Setting('CALENDAR_FIRST_DAY_OF_WEEK', '${toString instance.settings.calendar.firstDayOfWeek}');
            Setting('CALENDAR_SHOW_WEEK_OF_YEAR', ${boolToString instance.settings.calendar.showWeekNumber});
            Setting('ENTRY_PAGE', '${instance.settings.entryPage}');
            ${instance.extraConfig}
          '';
        }
      ) enabledInstances;

      services = {
        phpfpm.pools = mapAttrs' (
          name: instance:
          nameValuePair "grocy-${name}" {
            inherit (instance) user group;
            phpPackage = instance.package.passthru.phpPackage;

            settings = {
              catch_workers_output = true;
              group = mkDefault instance.group;
              "listen.group" = mkDefault webserverUser;
              "listen.owner" = mkDefault webserverUser;
              "php_admin_flag[log_errors]" = true;
              "php_admin_value[error_log]" = "stderr";
              pm = "dynamic";
              "pm.max_children" = "32";
              "pm.max_requests" = "500";
              "pm.max_spare_servers" = "4";
              "pm.min_spare_servers" = "2";
              "pm.start_servers" = "2";
              user = mkDefault instance.user;
            };

            phpEnv = {
              GROCY_CONFIG_FILE = "/etc/grocy-${name}/config.php";
              GROCY_DB_FILE = "${instance.dataDir}/grocy.db";
              GROCY_STORAGE_DIR = "${instance.dataDir}/storage";
              GROCY_PLUGIN_DIR = "${instance.dataDir}/plugins";
              GROCY_CACHE_DIR = "${instance.dataDir}/viewcache";
            };
          }
        ) enabledInstances;

        caddy = {
          snippets.coraza-grocy =
            let
              rule3 =
                pipe
                  [
                    920270
                    920420
                    921150
                    921200
                    930100
                    930110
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
                    941130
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

          virtualHosts = mkMerge (
            mapAttrsToList (
              name: instance:
              let
                fpm = config.services.phpfpm.pools."grocy-${name}";

                grocyCaddyConfig = ''
                  root * ${instance.package}/public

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
              {
                "${instance.site.fqdn}" = mkIf (elem "public" instance.site.exposure) {
                  extraConfig = ''
                    import tls-public
                    import encoding
                    import coraza-grocy

                    ${grocyCaddyConfig}
                  '';
                };

                "${instance.site.localFqdn}" = mkIf (elem "local" instance.site.exposure) {
                  extraConfig = ''
                    import tls-local
                    import encoding

                    ${grocyCaddyConfig}
                  '';
                };
              }
            ) enabledInstances
          );
        };

        homepage-dashboard.service-templates = mapAttrs' (
          _: instance:
          nameValuePair instance.homepage.templateName {
            inherit (instance.homepage) display;
            inherit (instance.site)
              href
              ping
              siteMonitor
              description
              ;
            icon = "grocy.png";

            widget = {
              enable = mkDefault false;
              url = instance.site.href;
              key = "{{${instance.homepage.apiKeyVariable}}}";
              refreshInterval = 60000;
              headers.GROCY-API-KEY = "{{${instance.homepage.apiKeyVariable}}}";
            }
            // elemAt [
              # 1. Stock health - four counts from a single call.
              {
                type = "customapi";
                url = "${instance.site.href}/api/stock/volatile";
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
                url = "${instance.site.href}/api/chores?order=next_estimated_execution_time&limit=5";
                method = "GET";
                display = "dynamic-list";
                headers.GROCY-API-KEY = "{{${instance.homepage.apiKeyVariable}}}";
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
          }
        ) homepageInstances;
      };

      systemd = {
        tmpfiles.rules = flatten (
          mapAttrsToList (
            _: instance:
            map (dir: "d '${instance.dataDir}/${dir}' - ${instance.user} ${instance.group} - -") [
              "viewcache"
              "plugins"
              "settingoverrides"
              "storage"
            ]
          ) enabledInstances
        );

        services = mapAttrs' (
          name: instance:
          nameValuePair "grocy-${name}-setup" {
            wantedBy = [ "multi-user.target" ];
            before = [ "phpfpm-grocy-${name}.service" ];
            unitConfig.RequiresMountsFor = [ instance.dataDir ];
            script = ''
              rm -rf ${instance.dataDir}/viewcache/*
            '';
          }
        ) enabledInstances;
      };

      programs.rust-motd.settings.service_status = mapAttrs' (
        name: instance:
        nameValuePair instance.homepage.display (
          removeSuffix ".service" config.systemd.services."phpfpm-grocy-${name}".name
        )
      ) enabledInstances;
    })
  ];
}
