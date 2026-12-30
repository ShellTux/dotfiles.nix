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
    mkForce
    mkIf
    mkOption
    types
    ;
  inherit (lib'.flake) mkDefaultRecursive;
  inherit (lib'.flake.networking) mkSiteOptions portFromAddress;

  harmoniaDashboard = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/nix-community/harmonia/main/harmonia-cache/harmonia-grafana-dashboard.json";
    hash = "sha256-e1Ai8fsF07iSPjDOs4d52UiI8NzGySDvTrfbT3+QeEU=";
  };

  port = portFromAddress cfg.cache.settings.bind;

  cfg = config.services.harmonia;
in
{
  options.services.harmonia = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = types.bool;
      default = false;
    };

    site = mkSiteOptions {
      subdomain = "cache";
      inherit (config.networking) fqdnOrHostName localFqdn;
      description = "Harmonia cache";
    };
  };

  config = mkIf (cfg.cache.enable && !cfg.disableModule) {
    services.harmonia = mkDefaultRecursive {
      cache = {
        settings.bind = mkForce "127.0.0.1:62866";
        signKeyPaths = [ config.sops.secrets."services/harmonia/priv-key".path ];
      };
    };

    services = {
      caddy = {
        virtualHosts = mkIf (cfg.site.reverse-proxy == "caddy") {
          "${cfg.site.fqdn}" = mkIf (elem "public" cfg.site.exposure) {
            extraConfig = ''
              import tls-public
              import encoding
              import coraza
              import reverse-proxy 127.0.0.1:${toString port}
            '';
          };

          "${cfg.site.localFqdn}" = mkIf (elem "local" cfg.site.exposure) {
            extraConfig = ''
              import tls-local
              import encoding
              import reverse-proxy 127.0.0.1:${toString port}
            '';
          };
        };
      };

      homepage-dashboard.service-templates.harmonia = {
        display = "Harmonia";
        inherit (cfg.site)
          href
          ping
          siteMonitor
          description
          ;
        icon = "harmonia.png";
      };

      prometheus.scrapeConfigs = [
        {
          job_name = "harmonia";
          scrape_interval = "15s";
          metrics_path = "/metrics";

          static_configs = [
            {
              targets = [ cfg.cache.settings.bind ];
            }
          ];
        }
      ];

      grafana.provision.dashboards.settings = {
        apiVersion = 1;

        providers = [
          {
            name = "Harmonia";
            orgId = 1;
            folder = "Nix Binary Cache";
            type = "file";
            disableDeletion = true;
            editable = false;

            options.path = "/etc/grafana/dashboards";
          }
        ];
      };
    };

    environment.etc."grafana/dashboards/harmonia.json".source = harmoniaDashboard;

    programs.rust-motd.settings.service_status.Harmonia = config.systemd.services.harmonia.name;

    sops.secrets = {
      "services/harmonia/priv-key".mode = "0400";
      "services/harmonia/pub-key" = { };
    };
  };
}
