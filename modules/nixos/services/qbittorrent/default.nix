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
    mkMerge
    optionalString
    mkEnableOption
    mkIf
    mkOption
    types
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;
  inherit (lib'.flake.networking) mkSiteOptions;

  caddyDownloadsPath = exposure: ''
    redir ${cfg.browser.path} ${cfg.browser.path}/ 308

    handle_path ${cfg.browser.path}* {
        ${optionalString (exposure == "public") "import authelia"}
        root * ${cfg.downloadsDir}
        file_server browse
    }
  '';

  cfg = config.services.qbittorrent;
in
{
  options.services.qbittorrent = {
    downloadsDir = mkOption {
      description = "Directory where downloads are saved.";
      type = types.str;
      default = "${cfg.profileDir}/qBittorrent/downloads";
      defaultText = lib.literalExpression "<profileDir>/qBittorrent/downloads";
    };

    site = mkSiteOptions {
      subdomain = "qbittorrent";
      inherit (config.networking) fqdnOrHostName localFqdn;
      description = "qBittorrent é um aplicativo cliente P2P multiplataforma, gratuito, livre e de código aberto para a rede BitTorrent.";
    };

    browser = {
      enable = mkEnableOption "Wether to enable downloads file browser";

      path = mkOption {
        description = "URL path of the downloads file browser.";
        type = types.str;
        default = "/navegar";
      };
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    services.qbittorrent = {
      package = pkgs.qbittorrent-nox;
      serverConfig = {
        Preferences = {
          # Alternative speed limits
          AltGlobalDLLimit = 100; # KiB/s
          AltGlobalUPLimit = 100; # KiB/s

          # Scheduler
          SchedulerEnabled = true;
          SchedulerStartTime = 480; # 08:00
          SchedulerEndTime = 1200; # 20:00

          # Ignore slow torrents when applying queue limits
          QueueingIgnoreSlowTorrents = true;
          SlowTorrentsDownloadRate = 10; # KiB/s
          SlowTorrentsUploadRate = 10; # KiB/s
          SlowTorrentsInactivityTimer = 60; # seconds

          # Torrent queueing
          MaxActiveDownloads = 5;
          MaxActiveUploads = 10;
          MaxActiveTorrents = 30;

          Connection = mkDefaultRecursiveIf config.services.i2pd.enable {
            EnableI2P = true;
            I2PAddress = "127.0.0.1";
            I2PPort = config.services.i2pd.settings.sam.port;
          };

          LegalNotice.Accepted = true;
          WebUI = {
            AlternativeUIEnabled = true;
            HostHeaderValidation = true;
            RootFolder = "${pkgs.vuetorrent}/share/vuetorrent";
            CSRFProtection = true;
            ClickjackingProtection = true;
            RefreshInterval = 1000;

            Username = "admin";
            # generate password with:
            # nix run git+https://codeberg.org/feathecutie/qbittorrent_password -- -p "$(read -s PASSWORD; echo $PASSWORD)"
            # Password_PBKDF2 = "<hash password>";
          };

          BitTorrent.Session.MaxActiveTorrents = 10;
        };

      };

      webuiPort = 9839;
    };

    services = {
      caddy.virtualHosts = mkMerge [
        (mkIf (cfg.site.reverse-proxy == "caddy") {
          "${cfg.site.fqdn}" = mkIf (elem "public" cfg.site.exposure) {
            extraConfig = ''
              import tls-public
              import encoding
              import coraza
              import reverse-proxy 127.0.0.1:${toString cfg.webuiPort}
            ''
            + optionalString cfg.browser.enable (caddyDownloadsPath "public");
          };

          "${cfg.site.localFqdn}" = mkIf (elem "local" cfg.site.exposure) {
            extraConfig = ''
              import tls-local
              import encoding
              import reverse-proxy 127.0.0.1:${toString cfg.webuiPort}
            ''
            + optionalString cfg.browser.enable (caddyDownloadsPath "local");
          };
        })
      ];

      homepage-dashboard.service-templates.qbittorrent = {
        display = "Qbittorrent";
        inherit (cfg.site)
          description
          href
          ping
          siteMonitor
          ;
        icon = "qbittorrent.png";

        widget = mkIf false {
          url = cfg.site.href;
          type = "qbittorrent";
          enableLeechProgress = true; # optional, defaults to false
          enableLeechSize = true; # optional, defaults to false
          key = "{{HOMEPAGE_VAR_QBITORRENT_KEY}}";
        };
      };
    };

    programs.rust-motd.settings.service_status.Qbittorrent = config.systemd.services.qbittorrent.name;

  };
}
