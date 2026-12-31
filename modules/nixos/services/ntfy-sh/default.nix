{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (builtins) elem;
  inherit (lib) mkIf;
  inherit (lib'.flake) mkDefaultRecursiveIf;
  inherit (lib'.flake.networking) mkSiteOptions;

  cfg = config.services.ntfy-sh;
in
{
  imports = [
    ./monitoring
  ];

  options.services.ntfy-sh = {
    site = mkSiteOptions {
      subdomain = "ntfy";
      inherit (config.networking) fqdnOrHostName localFqdn;
      description = "Push notifications over HTTP (pub-sub) for service alerts and manual warnings.";
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    services.ntfy-sh = {
      environmentFile = config.sops.secrets."services/ntfy-sh/environment".path;

      settings = {
        auth-default-access = "deny-all";
        base-url = cfg.site.href;
        behind-proxy = true;
        enable-login = true;
        require-login = true;
      };
    };

    services = {
      caddy = {
        snippets.coraza-ntfy = ''
          coraza_waf {
            load_owasp_crs

            directives `
              SecAction "id:7000001,phase:1,log,pass,ctl:ruleEngine=DetectionOnly,ctl:ruleRemoveById=911100"
              SecAction "id:7000002,phase:1,log,pass,ctl:ruleEngine=DetectionOnly,ctl:ruleRemoveById=920420"
              SecAction "id:7000003,phase:1,log,pass,ctl:ruleEngine=DetectionOnly,ctl:ruleRemoveById=921150"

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
              import coraza-ntfy
              import reverse-proxy ${cfg.settings.listen-http}
            '';
          };

          "${cfg.site.localFqdn}" = mkIf (elem "local" cfg.site.exposure) {
            extraConfig = ''
              import tls-local
              import encoding
              import reverse-proxy ${cfg.settings.listen-http}
            '';
          };
        };
      };

      homepage-dashboard.service-templates.ntfy = {
        display = "ntfy";
        inherit (cfg.site)
          href
          ping
          siteMonitor
          description
          ;
        icon = "ntfy.png";
      };
    };

    programs.rust-motd.settings.service_status.Ntfy = config.systemd.services.ntfy-sh.name;

    sops.secrets."services/ntfy-sh/environment" = {
      restartUnits = [ config.systemd.services.ntfy-sh.name ];
    };
  };
}
