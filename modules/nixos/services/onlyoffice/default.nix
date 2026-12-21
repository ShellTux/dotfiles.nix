{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (builtins) elem;
  inherit (lib)
    mkDefault
    mkIf
    mkOption
    ;
  inherit (lib.types) bool;
  inherit (lib'.flake.networking) mkSiteOptions;
  inherit (lib'.flake.systemd) serviceName;

  sops = {
    owner = "onlyoffice";
    group = "onlyoffice";
    mode = "0400";

    # Restart the service when the secret changes
    restartUnits = [ "onlyoffice-docservice.service" ];
  };

  cfg = config.services.onlyoffice;
in
{
  options.services.onlyoffice = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = bool;
      default = false;
    };

    site = mkSiteOptions {
      subdomain = "onlyoffice";
      inherit (config.networking) fqdnOrHostName localFqdn;
      description = "ONLYOFFICE is an open-source office suite for viewing, editing, and collaborating on documents, spreadsheets, presentations, forms, and PDFs — on the web, desktop, and mobile.";
    };
  };

  config = mkIf (cfg.enable && !cfg.disableModule) {
    services.onlyoffice = {
      jwtSecretFile = mkDefault config.sops.secrets."services/onlyoffice/jwtSecretFile".path;
      securityNonceFile = mkDefault config.sops.secrets."services/onlyoffice/securityNonceFile".path;
    };

    services = {
      caddy = mkIf (cfg.site.reverse-proxy == "caddy") {
        snippets.coraza-onlyoffice = mkDefault ''
          coraza_waf {
            load_owasp_crs

            directives `
              SecAction "id:3000001,phase:1,log,pass,ctl:ruleEngine=DetectionOnly,ctl:ruleRemoveById=941100"
              SecAction "id:3000002,phase:1,log,pass,ctl:ruleEngine=DetectionOnly,ctl:ruleRemoveById=941130"
              SecAction "id:3000003,phase:1,log,pass,ctl:ruleEngine=DetectionOnly,ctl:ruleRemoveById=920420"
              SecAction "id:3000004,phase:1,log,pass,ctl:ruleEngine=DetectionOnly,ctl:ruleRemoveById=932235"

              Include @coraza.conf-recommended
              Include @crs-setup.conf.example
              Include @owasp_crs/*.conf

              SecRuleEngine On
            `
          }
        '';

        virtualHosts = mkIf (cfg.site.reverse-proxy == "caddy") {
          "${cfg.site.fqdn}" = mkIf (elem "public" cfg.site.exposure) {
            extraConfig = ''
              import tls-public
              import encoding
              import coraza-onlyoffice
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
    };

    programs.rust-motd.settings.service_status.OnlyOffice =
      serviceName config.systemd.services.onlyoffice;

    sops.secrets = {
      "services/onlyoffice/jwtSecretFile" = sops;
      "services/onlyoffice/securityNonceFile" = sops // {
        group = "nginx";
        mode = "0440";
      };
    };
  };
}
