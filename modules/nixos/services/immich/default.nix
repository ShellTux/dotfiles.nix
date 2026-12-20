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
    isString
    map
    ;
  inherit (lib)
    hasInfix
    mkDefault
    mkEnableOption
    mkIf
    mkOption
    optionals
    pipe
    types
    ;
  inherit (lib'.flake.networking) mkSiteOptions;
  inherit (lib'.flake.systemd) serviceName;

  defaultTarget = source: "/srv/immich/${baseNameOf source}";

  normalizeMount =
    entry:
    if isString entry then
      if hasInfix ":" entry then entry else "${entry}:${defaultTarget entry}"
    else
      let
        inherit (entry) source;
        target = if entry.target != null then entry.target else defaultTarget source;
      in
      "${source}:${target}";

  rules."/api/" =
    pipe
      [
        911100
        930120
        934110
      ]
      [
        (map toString)
        (map (id: "ctl:ruleRemoveById=${id}"))
        (concatStringsSep ",")
      ];

  cfg = config.services.immich;
in
{
  options.services.immich = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = types.bool;
      default = false;
    };

    site = mkSiteOptions {
      subdomain = "immich";
      inherit (config.networking) fqdnOrHostName localFqdn;
      description = "Self-hosted photo and video management solution. Easily back up, organize, and manage your photos on your own server. Immich helps you browse, search and organize your photos and videos with ease, without sacrificing your privacy.";
    };

    hardwareAcceleration = mkEnableOption "Whether to enable hardware acceleration";

    extraGroups = mkOption {
      description = "immich extra groups";
      type = types.listOf types.str;
      default = [ ];
    };

    readOnlyMediaPaths = mkOption {
      default = [ ];

      type = types.listOf (
        types.oneOf [
          types.str
          (types.submodule {
            options = {
              source = mkOption {
                type = types.str;
                description = "Source path on the host.";
              };

              target = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = ''
                  Target path exposed inside the Immich
                  service namespace.

                  Defaults to:
                  /srv/immich/<basename(source)>
                '';
              };
            };
          })
        ]
      );

      example = [
        "/mnt/media/photos"

        "/mnt/media/photos:/srv/immich/photos"

        {
          source = "/mnt/media/photos";
          target = "/srv/immich/photos";
        }

        {
          source = "/mnt/media/photos";
        }
      ];

      description = ''
        Read-only media paths exposed to Immich using
        systemd's BindReadOnlyPaths.

        Supported formats:

        - /host/path
        - /host/path:/target/path
        - { source = "..."; target = "..."; }
        - { source = "..."; }

        When no target is specified, the path is mounted at:

          /srv/immich/<basename(source)>
      '';
    };
  };

  config = mkIf (cfg.enable && !cfg.disableModule) {
    services.immich = {
      host = "127.0.0.1";

      accelerationDevices = mkIf cfg.hardwareAcceleration [ "/dev/dri/renderD128" ];

      environment = {
        IMMICH_LOG_LEVEL = "verbose";
      };
    };

    services = {
      caddy = {
        snippets.coraza-immich = mkDefault ''
          coraza_waf {
            load_owasp_crs

            directives `
              SecRule REQUEST_URI "@beginsWith /api/" "id:6000001,phase:1,pass,log,${rules."/api/"}"

              Include @coraza.conf-recommended
              Include @crs-setup.conf.example
              Include @owasp_crs/*.conf

              SecRuleEngine On
            `
          }
        '';

        virtualHosts = {
          "${cfg.site.fqdn}" = mkIf (elem "public" cfg.site.exposure) {
            extraConfig = ''
              import tls-public
              import encoding
              import coraza-immich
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
      };

      homepage-dashboard.service-templates.immich = {
        display = "Immich";
        inherit (cfg.site)
          href
          ping
          siteMonitor
          description
          ;
        icon = "immich.png";

        widget = {
          url = cfg.site.href;

          type = "immich";
          key = "{{HOMEPAGE_VAR_IMMICH_KEY}}";
          fields = [
            "users"
            "photos"
            "videos"
            "storage"
          ];
          version = 2;
        };
      };
    };

    programs.rust-motd.settings.service_status = {
      "Immich (Server)" = serviceName config.systemd.services.immich-server;
      "Immich (Machine Learning)" = serviceName config.systemd.services.immich-machine-learning;
    };

    users.users.${cfg.user}.extraGroups =
      cfg.extraGroups
      ++ optionals cfg.hardwareAcceleration [
        "video"
        "render"
      ];

    systemd.services.immich-server.serviceConfig.BindReadOnlyPaths =
      map normalizeMount cfg.readOnlyMediaPaths;
  };
}
