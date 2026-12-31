{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (builtins) elem;
  inherit (lib) mkIf mkOption types;
  inherit (lib'.flake) mkDefaultRecursiveIf;
  inherit (lib'.flake.networking) mkSiteOptions;

  cfg = config.services.deluge;
in
{
  options.services.deluge = {
    site = mkSiteOptions {
      subdomain = "deluge";
      inherit (config.networking) fqdnOrHostName localFqdn;
      description = "Deluge is a lightweight, Free Software, cross-platform BitTorrent client";
    };

    downloadPath = mkOption {
      description = "Download path";
      type = types.path;
      default = "${cfg.dataDir}/Downloads";
      defaultText = lib.literalExpression "<dataDir>/Downloads";
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    services.deluge = {
      extraPackages = [
        pkgs.unzip
        pkgs.gnutar
        pkgs.xz
        pkgs.bzip2
      ];

      web.enable = true;
    };

    services = {
      caddy.virtualHosts = mkIf (cfg.site.reverse-proxy == "caddy") {
        "${cfg.site.fqdn}" = mkIf (elem "public" cfg.site.exposure) {
          extraConfig = ''
            import tls-public
            import encoding
            import coraza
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

      homepage-dashboard.service-templates.collabora = {
        display = "Deluge";
        inherit (cfg.site)
          href
          ping
          siteMonitor
          description
          ;
        icon = "deluge.png";
      };
    };

    programs.rust-motd.settings.service_status.Deluge = config.systemd.services.delugeweb.name;

    systemd.tmpfiles.rules = [
      (mkIf (cfg.downloadPath != null) "d ${cfg.downloadPath} 0755 ${cfg.user} ${cfg.group} - -")
    ];
  };
}
