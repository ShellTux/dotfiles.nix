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
    mkEnableOption
    mkIf
    mkOption
    types
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;
  inherit (lib'.flake.networking) mkSiteOptions;

  cfg = config.services.mkdocs;

  siteRoot = pkgs.runCommand "mkdocs-site" { nativeBuildInputs = [ pkgs.mkdocs ]; } ''
    cp -r ${cfg.src} src
    chmod -R u+w src
    cd src
    mkdocs build --site-dir "$out"
  '';
in
{
  options.services.mkdocs = {
    enable = mkEnableOption "MkDocs static site";

    src = mkOption {
      description = "Path to the MkDocs project to build and serve.";
      type = types.path;
    };

    site = mkSiteOptions {
      subdomain = "mkdocs";
      inherit (config.networking) fqdnOrHostName localFqdn;
      description = "MkDocs static documentation site.";
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    services.caddy.virtualHosts = mkIf (cfg.site.reverse-proxy == "caddy") {
      "${cfg.site.fqdn}" = mkIf (elem "public" cfg.site.exposure) {
        extraConfig = ''
          import tls-public
          import encoding
          import coraza
          root * ${siteRoot}
          file_server
        '';
      };

      "${cfg.site.localFqdn}" = mkIf (elem "local" cfg.site.exposure) {
        extraConfig = ''
          import tls-local
          import encoding
          root * ${siteRoot}
          file_server
        '';
      };
    };
  };
}
