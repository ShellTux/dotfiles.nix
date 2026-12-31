{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (builtins)
    attrNames
    lessThan
    match
    sort
    ;
  inherit (lib) flatten pipe toIntBase10;
  inherit (lib.lists) unique;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  caddyPorts = pipe cfg.virtualHosts [
    attrNames
    (map (match ".*:([0-9]+)"))
    (map (m: if m == null then [ "443" ] else m))
    flatten
    unique
    (map toIntBase10)
    (sort lessThan)
  ];

  sopsConfig = {
    owner = cfg.user;
    restartUnits = [ config.systemd.services.caddy.name ];
  };

  cfg = config.services.caddy;
in
{
  imports = [
    ./snippets
  ];

  config = mkDefaultRecursiveIf cfg.enable {
    services.caddy = {
      package = pkgs.caddy.withPlugins {
        plugins = [
          "github.com/caddy-dns/duckdns@v0.5.0"
          "github.com/corazawaf/coraza-caddy/v2@v2.6.1"
          "github.com/mholt/caddy-l4@v0.1.2"
          "github.com/mholt/caddy-ratelimit@v0.1.0"
          "github.com/porech/caddy-maxmind-geolocation@v1.0.3"
        ];
        hash = "sha256-fX9nFE9JB+mAN5U8b7COUzhxk+/UBqtbqxrDzThMcdE=";
      };

      globalConfig = ''
        order coraza_waf first
      '';

      environmentFile = config.sops.secrets."services/caddy/environmentFile".path;
    };

    networking.firewall.allowedTCPPorts = caddyPorts;

    programs.rust-motd.settings.service_status.Caddy = config.systemd.services.caddy.name;

    sops.secrets = {
      "tls/crt" = sopsConfig;
      "tls/key" = sopsConfig;
      "services/caddy/environmentFile" = sopsConfig;
    };
  };
}
