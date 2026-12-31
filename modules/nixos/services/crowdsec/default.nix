{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (lib) optional;
  inherit (lib'.flake) mkDefaultRecursiveIf;
  inherit (config.services)
    authelia
    caddy
    grafana
    immich
    jellyfin
    mealie
    openssh
    sshd
    vaultwarden
    ;

  rootDir = "/var/lib/crowdsec";
  stateDir = "${rootDir}/state";

  cfg = config.services.crowdsec;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.crowdsec = {
      settings = {
        general.api.server.enable = true;
        lapi.credentialsFile = "${stateDir}/lapi.yaml";
        capi.credentialsFile = "${stateDir}/capi.yaml";
        console.tokenFile = config.sops.secrets."crowdsec/enrollKey".path;
      };

      hub.collections = [
        "crowdsecurity/linux"
      ]
      ++ optional authelia.enabled "LePresidente/authelia"
      ++ optional caddy.enable "crowdsecurity/caddy"
      ++ optional grafana.enable "LePresidente/grafana"
      ++ optional immich.enable "gauth-fr/immich"
      ++ optional jellyfin.enable "LePresidente/jellyfin"
      ++ optional mealie.enable "Jgigantino31/mealie"
      ++ optional (openssh.enable || sshd.enable) "crowdsecurity/sshd"
      ++ optional vaultwarden.enable "Dominic-Wagner/vaultwarden";

      localConfig.acquisitions =
        optional authelia.enabled {
          filenames = [ ];
          labels.type = "authelia";
        }
        ++ optional caddy.enable {
          filenames = [ "${caddy.logDir}/*.log" ];
          labels.type = "caddy";
        }
        ++ optional jellyfin.enable {
          filenames = [ "${jellyfin.logDir}/log_*.log" ];
          labels.type = "jellyfin";
        }
        ++ optional vaultwarden.enable {
          source = "journalctl";
          journalctl_filter = [ "SYSLOG_IDENTIFIER=vaultwarden" ];
          labels.type = "syslog";
        }
        ++ optional grafana.enable {
          filenames = [ ];
          labels.type = "grafana";
        }
        ++ optional immich.enable {
          filenames = [ ];
          labels.type = "immich";
        }
        ++ optional mealie.enable {
          filenames = [ ];
          labels.type = "mealie";
        };
    };

    users.users.crowdsec.extraGroups = [ "systemd-journal" ] ++ optional caddy.enable caddy.group;

    sops.secrets."services/crowdsec/enrollKey" = {
      group = "crowdsec";
      owner = "crowdsec";
    };
  };
}
