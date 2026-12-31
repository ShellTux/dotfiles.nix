{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  inherit (builtins) toJSON;
  inherit (lib)
    getExe
    literalExpression
    mkEnableOption
    mkIf
    mkOption
    types
    ;
  inherit (import ../lib.nix { inherit config lib pkgs; })
    mkMessageOptions
    priorityType
    publisher
    tokenPath
    ;

  cfg = config.services.ntfy-sh;
  mon = cfg.monitoring;

  diskSpaceMonitor = pkgs.callPackage ./check { inherit publisher; };

  lowDiskSpaceConfig = toJSON {
    inherit (mon.lowDiskSpace)
      mountPoints
      priority
      tags
      title
      topic
      ;
    tokenFile = tokenPath;
    url = mon.publishUrl;
  };
in
{
  options.services.ntfy-sh.monitoring.lowDiskSpace = {
    enable = mkEnableOption "publishing low disk space alerts";

    mountPoints = mkOption {
      type = types.attrsOf (
        types.submodule {
          options = {
            freeThresholdPercentage = mkOption {
              type = types.ints.between 1 99;
              default = 10;
              description = ''
                Percentage of free disk space at or below which a low disk space alert
                is published for this mount point.
              '';
            };

            priority = mkOption {
              type = types.nullOr priorityType;
              default = null;
              description = ''
                ntfy message priority for this mount point: either 1-5 or a label
                (min, low, default, high, max). Falls back to `lowDiskSpace.priority`
                when null.
              '';
            };
          };
        }
      );
      default = {
        "/" = { };
      };
      description = "Mount points to check for available disk space, each with its own free space threshold.";
    };

    checkInterval = mkOption {
      type = types.str;
      default = "*-*-* *:00,15,30,45:00";
      description = ''
        systemd calendar expression for disk space checks. The default runs at
        minutes 00, 15, 30, and 45 of every hour.
      '';
    };
  }
  // mkMessageOptions {
    topic = "disk";
    title = "Low disk space on ${config.networking.fqdnOrHostName}";
    titleDefaultText = literalExpression ''"Low disk space on <hostname>"'';
    priority = 5;
    tags = [
      "warning"
      "floppy_disk"
    ];
  };

  config = mkIf (cfg.enable && mon.lowDiskSpace.enable) {
    sops.secrets.${mon.publishTokenSecret} = { };

    systemd.services.ntfy-low-disk-space = {
      description = "Publish low disk space alerts to ntfy";
      bindsTo = [ "ntfy-sh.service" ];
      after = [
        "network-online.target"
        "ntfy-sh.service"
      ];
      wants = [ "network-online.target" ];

      serviceConfig = {
        Type = "oneshot";
        NoNewPrivileges = true;
        ProtectHome = true;
        ProtectSystem = "strict";
        PrivateTmp = true;
        ExecStart = utils.escapeSystemdExecArgs [
          (getExe diskSpaceMonitor)
          lowDiskSpaceConfig
        ];
      };
    };

    systemd.timers = {
      ntfy-low-disk-space = {
        description = "Check disk space and publish low disk space alerts to ntfy";
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = mon.lowDiskSpace.checkInterval;
          Unit = "ntfy-low-disk-space.service";
          OnBootSec = "5min";
        };
      };
    };

    programs.rust-motd.settings.service_status."Ntfy (low disk space)" =
      config.systemd.timers.ntfy-low-disk-space.name;
  };
}
