{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (builtins) toJSON;
  inherit (lib)
    mkOption
    mkEnableOption
    getExe
    types
    pipe
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  systemd-script = getExe (pkgs.callPackage ./script { });

  # Speed thresholds in Mbit/s
  download-gradient = {
    orange = 100;
    yellow = 300;
    green = 500;
  };

  upload-gradient = {
    orange = 50;
    yellow = 150;
    green = 300;
  };

  # Ping thresholds in ms
  ping-bands = {
    yellow = 20;
    red = 50;
  };

  # Last run age thresholds in seconds
  stale-bands = {
    yellow = 3600;
    red = 7200;
  };

  history-colors = {
    download = "orange";
    upload = "blue";
  };

  mkSpeedThresholds = gradient: {
    mode = "absolute";
    steps = [
      {
        color = "red";
      }
      {
        color = "orange";
        value = gradient.orange;
      }
      {
        color = "yellow";
        value = gradient.yellow;
      }
      {
        color = "green";
        value = gradient.green;
      }
    ];
  };

  download-thresholds = mkSpeedThresholds download-gradient;
  upload-thresholds = mkSpeedThresholds upload-gradient;

  speed-reference-thresholds = {
    mode = "absolute";
    steps = [
      {
        color = "green";
      }
      {
        color = "green";
        value = upload-gradient.green;
      }
      {
        color = "green";
        value = download-gradient.green;
      }
    ];
  };

  ping-thresholds = {
    mode = "absolute";
    steps = [
      {
        color = "green";
      }
      {
        color = "yellow";
        value = ping-bands.yellow;
      }
      {
        color = "red";
        value = ping-bands.red;
      }
    ];
  };

  stale-thresholds = {
    mode = "absolute";
    steps = [
      {
        color = "green";
      }
      {
        color = "yellow";
        value = stale-bands.yellow;
      }
      {
        color = "red";
        value = stale-bands.red;
      }
    ];
  };

  speedtest-dashboard =
    pipe
      {
        annotations = {
          list = [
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
              target = {
                limit = 100;
                matchAny = false;
                tags = [ ];
                type = "dashboard";
              };
              type = "dashboard";
            }
          ];
        };

        editable = true;
        fiscalYearStartMonth = 0;
        graphTooltip = 1;
        schemaVersion = 41;
        tags = [
          "network"
          "speedtest"
        ];
        timezone = "browser";
        title = "Internet Speed";
        version = 1;

        templating = {
          list = [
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
          ];
        };

        time = {
          from = "now-30d";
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
                thresholds = download-thresholds;
                unit = "Mbits";
              };
              overrides = [ ];
            };
            gridPos = {
              h = 5;
              w = 6;
              x = 0;
              y = 0;
            };
            id = 1;
            options = {
              colorMode = "value";
              graphMode = "area";
              justifyMode = "auto";
              orientation = "auto";
              reduceOptions = {
                calcs = [ "lastNotNull" ];
                fields = "";
                values = false;
              };
              textMode = "auto";
            };
            targets = [
              {
                editorMode = "code";
                expr = "speedtest_download_bits_per_second / 1e6";
                instant = true;
                range = false;
                refId = "A";
              }
            ];
            title = "Download";
            type = "stat";
          }

          {
            datasource = {
              type = "prometheus";
              uid = "\${ds_prometheus}";
            };
            fieldConfig = {
              defaults = {
                color.mode = "thresholds";
                thresholds = upload-thresholds;
                unit = "Mbits";
              };
              overrides = [ ];
            };
            gridPos = {
              h = 5;
              w = 6;
              x = 6;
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
                expr = "speedtest_upload_bits_per_second / 1e6";
                instant = true;
                range = false;
                refId = "A";
              }
            ];
            title = "Upload";
            type = "stat";
          }

          {
            datasource = {
              type = "prometheus";
              uid = "\${ds_prometheus}";
            };
            fieldConfig = {
              defaults = {
                color.mode = "thresholds";
                thresholds = ping-thresholds;
                unit = "ms";
              };
              overrides = [ ];
            };
            gridPos = {
              h = 5;
              w = 6;
              x = 12;
              y = 0;
            };
            id = 3;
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
                expr = "speedtest_ping_milliseconds";
                instant = true;
                range = false;
                refId = "A";
              }
            ];
            title = "Ping";
            type = "stat";
          }

          {
            datasource = {
              type = "prometheus";
              uid = "\${ds_prometheus}";
            };
            fieldConfig = {
              defaults = {
                color.mode = "thresholds";
                thresholds = stale-thresholds;
                unit = "s";
              };
              overrides = [ ];
            };
            gridPos = {
              h = 5;
              w = 6;
              x = 18;
              y = 0;
            };
            id = 4;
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
                expr = "time() - speedtest_last_run_timestamp";
                instant = true;
                range = false;
                refId = "A";
              }
            ];
            title = "Last Run Age";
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
                custom.thresholdsStyle.mode = "dashed";
                thresholds = speed-reference-thresholds;
                unit = "Mbits";
              };
              overrides = [
                {
                  matcher = {
                    id = "byRegexp";
                    options = "^Download$";
                  };
                  properties = [
                    {
                      id = "color";
                      value = {
                        fixedColor = history-colors.download;
                        mode = "fixed";
                      };
                    }
                  ];
                }
                {
                  matcher = {
                    id = "byRegexp";
                    options = "^Upload$";
                  };
                  properties = [
                    {
                      id = "color";
                      value = {
                        fixedColor = history-colors.upload;
                        mode = "fixed";
                      };
                    }
                  ];
                }
              ];
            };
            gridPos = {
              h = 10;
              w = 24;
              x = 0;
              y = 5;
            };
            id = 5;
            options = {
              legend = {
                calcs = [
                  "min"
                  "mean"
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
                expr = "speedtest_download_bits_per_second / 1e6";
                legendFormat = "Download";
                range = true;
                refId = "A";
              }
              {
                editorMode = "code";
                expr = "speedtest_upload_bits_per_second / 1e6";
                legendFormat = "Upload";
                range = true;
                refId = "B";
              }
            ];
            title = "Bandwidth History";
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
                custom = {
                  axisMin = 0;
                  axisMax = 100;
                };
                thresholds = ping-thresholds;
                unit = "ms";
              };
              overrides = [
                {
                  matcher = {
                    id = "byRegexp";
                    options = "^Ping \\(raw\\)$";
                  };
                  properties = [
                    {
                      id = "custom.hideFrom";
                      value = {
                        legend = true;
                        tooltip = false;
                        viz = false;
                      };
                    }
                  ];
                }
                {
                  matcher = {
                    id = "byRegexp";
                    options = "^Ping$";
                  };
                  properties = [
                    {
                      id = "custom.hideFrom";
                      value = {
                        legend = false;
                        tooltip = true;
                        viz = true;
                      };
                    }
                  ];
                }
              ];
            };
            gridPos = {
              h = 8;
              w = 12;
              x = 0;
              y = 15;
            };
            id = 6;
            options = {
              legend = {
                calcs = [
                  "min"
                  "mean"
                  "max"
                ];
                displayMode = "table";
                placement = "bottom";
                showLegend = true;
              };
            };
            targets = [
              {
                editorMode = "code";
                expr = "speedtest_ping_milliseconds";
                legendFormat = "Ping (raw)";
                range = true;
                refId = "A";
              }
              {
                editorMode = "code";
                expr = "speedtest_ping_milliseconds <= 100";
                legendFormat = "Ping";
                range = true;
                refId = "B";
              }
            ];
            title = "Ping History";
            type = "timeseries";
          }

          {
            datasource = {
              type = "prometheus";
              uid = "\${ds_prometheus}";
            };
            fieldConfig = {
              defaults.unit = "none";
              overrides = [ ];
            };
            gridPos = {
              h = 8;
              w = 12;
              x = 12;
              y = 15;
            };
            id = 7;
            options = {
              showHeader = true;
            };
            transformations = [
              {
                id = "organize";
                options = {
                  excludeByName = {
                    Time = true;
                    Value = true;
                  };
                  indexByName = { };
                  renameByName = {
                    name = "Server";
                    sponsor = "Sponsor";
                  };
                };
              }
            ];
            targets = [
              {
                editorMode = "code";
                expr = "speedtest_server_info";
                format = "table";
                instant = true;
                refId = "A";
              }
            ];
            title = "Server Information";
            type = "table";
          }
        ];
      }
      [
        toJSON
        (pkgs.writeText "speedtest.json")
      ];

  cfg = config.services.grafana;
in
{
  options.services.grafana.speedtest-exporter = {
    enable = mkEnableOption "Whether to enable speedtest reports";

    intervalSeconds = mkOption {
      description = "Seconds between speed tests.";
      type = types.int;
      default = 3600;
    };

    initialDelaySeconds = mkOption {
      description = "Seconds to wait before the first speed test.";
      type = types.int;
      default = 30;
    };

    metricsDir = mkOption {
      description = "Directory where the metrics files are written.";
      type = types.str;
      default = "/var/lib/prometheus-node-exporter-text-files";
    };
  };

  config = mkDefaultRecursiveIf (cfg.enable && cfg.speedtest-exporter.enable) {

    systemd = {
      services.speedtest-exporter = {
        description = "Run a speed test and export metrics";

        after = [
          "network-online.target"
          "prometheus-node-exporter.service"
        ];

        wants = [ "network-online.target" ];

        environment.METRICS_DIR = cfg.speedtest-exporter.metricsDir;

        serviceConfig = {
          Type = "oneshot";
          ExecStart = systemd-script;
        };
      };

      timers.speedtest-exporter = {
        description = "Run periodic speed tests";
        wantedBy = [ "timers.target" ];

        timerConfig = {
          OnBootSec = "${toString cfg.speedtest-exporter.initialDelaySeconds}s";
          OnUnitActiveSec = "${toString cfg.speedtest-exporter.intervalSeconds}s";
          Persistent = true;
        };
      };

      # TODO: only permissions for prometheus
      tmpfiles.rules = [
        "d ${cfg.speedtest-exporter.metricsDir} 0755 root root -"
        "L+ /var/lib/grafana/dashboards/speedtest.json - - - - ${speedtest-dashboard}"
      ];

    };

    services = {
      grafana.provision.dashboards.settings.providers = [
        {
          name = "Speedtest";
          options.path = speedtest-dashboard;
        }
      ];

      prometheus.exporters.node.extraFlags = [
        "--collector.textfile.directory=${cfg.speedtest-exporter.metricsDir}"
      ];
    };
  };
}
