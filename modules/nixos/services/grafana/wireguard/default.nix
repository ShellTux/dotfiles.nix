{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (builtins) toJSON toString;
  inherit (lib)
    mkEnableOption
    mkOption
    pipe
    types
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.grafana;
  wgCfg = cfg.wireguard;

  wireguard-dashboard =
    pipe
      {
        annotations.list = [
          {
            builtIn = 1;
            datasource = {
              type = "datasource";
              uid = "grafana";
            };
            enable = true;
            hide = true;
            iconColor = "rgba(0, 211, 255, 1)";
            name = "Annotations & Alerts";
            type = "dashboard";
          }
        ];

        editable = true;
        fiscalYearStartMonth = 0;
        graphTooltip = 1;
        schemaVersion = 41;
        tags = [
          "network"
          "wireguard"
        ];
        timezone = "browser";
        title = "WireGuard";
        version = 1;

        templating.list = [
          {
            current = { };
            includeAll = false;
            label = "Datasource";
            name = "ds_prometheus";
            options = [ ];
            query = "prometheus";
            refresh = 1;
            regex = "";
            type = "datasource";
          }
          {
            current = { };
            datasource = {
              type = "prometheus";
              uid = "\${ds_prometheus}";
            };
            definition = "label_values(wireguard_latest_handshake_seconds, interface)";
            includeAll = true;
            label = "Interface";
            multi = true;
            name = "interface";
            query = {
              query = "label_values(wireguard_latest_handshake_seconds, interface)";
              refId = "PrometheusVariableQueryEditor-VariableQuery";
            };
            refresh = 1;
            type = "query";
          }
        ];

        time = {
          from = "now-24h";
          to = "now";
        };

        panels = [
          {
            datasource = {
              type = "prometheus";
              uid = "\${ds_prometheus}";
            };
            fieldConfig = {
              defaults = {
                color.mode = "thresholds";
                thresholds = {
                  mode = "absolute";
                  steps = [
                    { color = "green"; }
                    {
                      color = "yellow";
                      value = 180;
                    }
                    {
                      color = "red";
                      value = 300;
                    }
                  ];
                };
                unit = "s";
              };
              overrides = [ ];
            };
            gridPos = {
              h = 8;
              w = 8;
              x = 0;
              y = 0;
            };
            id = 1;
            options = {
              colorMode = "value";
              graphMode = "none";
              reduceOptions = {
                calcs = [ "lastNotNull" ];
                fields = "";
                values = false;
              };
            };
            targets = [
              {
                editorMode = "code";
                expr = "time() - wireguard_latest_handshake_seconds{interface=~\"$interface\"}";
                instant = true;
                legendFormat = "{{public_key}}";
                range = false;
                refId = "A";
              }
            ];
            title = "Time Since Last Handshake";
            type = "stat";
          }
          {
            datasource = {
              type = "prometheus";
              uid = "\${ds_prometheus}";
            };
            fieldConfig = {
              defaults = {
                color.mode = "palette-classic";
                unit = "bytes";
              };
              overrides = [ ];
            };
            gridPos = {
              h = 8;
              w = 8;
              x = 8;
              y = 0;
            };
            id = 2;
            options = {
              colorMode = "value";
              graphMode = "area";
              reduceOptions = {
                calcs = [ "lastNotNull" ];
                fields = "";
                values = false;
              };
            };
            targets = [
              {
                editorMode = "code";
                expr = "wireguard_received_bytes_total{interface=~\"$interface\"}";
                instant = true;
                legendFormat = "{{public_key}} rx";
                range = false;
                refId = "A";
              }
            ];
            title = "Received Bytes";
            type = "stat";
          }
          {
            datasource = {
              type = "prometheus";
              uid = "\${ds_prometheus}";
            };
            fieldConfig = {
              defaults = {
                color.mode = "palette-classic";
                unit = "bytes";
              };
              overrides = [ ];
            };
            gridPos = {
              h = 8;
              w = 8;
              x = 16;
              y = 0;
            };
            id = 3;
            options = {
              colorMode = "value";
              graphMode = "area";
              reduceOptions = {
                calcs = [ "lastNotNull" ];
                fields = "";
                values = false;
              };
            };
            targets = [
              {
                editorMode = "code";
                expr = "wireguard_sent_bytes_total{interface=~\"$interface\"}";
                instant = true;
                legendFormat = "{{public_key}} tx";
                range = false;
                refId = "A";
              }
            ];
            title = "Sent Bytes";
            type = "stat";
          }
          {
            datasource = {
              type = "prometheus";
              uid = "\${ds_prometheus}";
            };
            fieldConfig = {
              defaults = {
                color.mode = "palette-classic";
                unit = "Bps";
              };
              overrides = [ ];
            };
            gridPos = {
              h = 10;
              w = 24;
              x = 0;
              y = 8;
            };
            id = 4;
            options = {
              legend = {
                calcs = [
                  "lastNotNull"
                  "max"
                ];
                displayMode = "table";
                placement = "bottom";
                showLegend = true;
              };
              tooltip = {
                mode = "multi";
                sort = "none";
              };
            };
            targets = [
              {
                editorMode = "code";
                expr = "rate(wireguard_received_bytes_total{interface=~\"$interface\"}[5m])";
                legendFormat = "{{public_key}} rx";
                range = true;
                refId = "A";
              }
              {
                editorMode = "code";
                expr = "rate(wireguard_sent_bytes_total{interface=~\"$interface\"}[5m])";
                legendFormat = "{{public_key}} tx";
                range = true;
                refId = "B";
              }
            ];
            title = "Bandwidth";
            type = "timeseries";
          }
          {
            datasource = {
              type = "prometheus";
              uid = "\${ds_prometheus}";
            };
            fieldConfig = {
              defaults = {
                color.mode = "thresholds";
                thresholds = {
                  mode = "absolute";
                  steps = [
                    { color = "green"; }
                    {
                      color = "yellow";
                      value = 180;
                    }
                    {
                      color = "red";
                      value = 300;
                    }
                  ];
                };
                unit = "s";
              };
              overrides = [ ];
            };
            gridPos = {
              h = 8;
              w = 24;
              x = 0;
              y = 18;
            };
            id = 5;
            options = {
              legend = {
                displayMode = "table";
                placement = "bottom";
                showLegend = true;
              };
              tooltip = {
                mode = "multi";
                sort = "none";
              };
            };
            targets = [
              {
                editorMode = "code";
                expr = "time() - wireguard_latest_handshake_seconds{interface=~\"$interface\"}";
                legendFormat = "{{public_key}}";
                range = true;
                refId = "A";
              }
            ];
            title = "Handshake Age Over Time";
            type = "timeseries";
          }
        ];
      }
      [
        toJSON
        (pkgs.writeText "wireguard.json")
      ];
in
{
  options.services.grafana.wireguard = {
    enable = mkEnableOption "WireGuard Grafana dashboard and Prometheus exporter";

    listenAddress = mkOption {
      type = types.str;
      default = "127.0.0.1";
      description = "Address for the WireGuard Prometheus exporter to listen on.";
    };

    port = mkOption {
      type = types.port;
      default = 9586;
      description = "Port for the WireGuard Prometheus exporter to listen on.";
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    services = {
      prometheus = {
        exporters.wireguard = {
          enable = true;
          inherit (wgCfg) listenAddress port;
          withRemoteIp = true;
        };

        scrapeConfigs = [
          {
            job_name = "${config.networking.hostName}-wireguard";
            scrape_interval = "30s";
            static_configs = [
              {
                targets = [ "${wgCfg.listenAddress}:${toString wgCfg.port}" ];
              }
            ];
          }
        ];
      };

      grafana.provision.dashboards.settings.providers = [
        {
          name = "WireGuard";
          options.path = wireguard-dashboard;
        }
      ];
    };

    systemd.tmpfiles.rules = [
      "L+ /var/lib/grafana/dashboards/wireguard.json - - - - ${wireguard-dashboard}"
    ];

    programs.rust-motd.settings.service_status."Prometheus Wireguard Exporter" =
      config.systemd.services.prometheus-wireguard-exporter.name;
  };
}
