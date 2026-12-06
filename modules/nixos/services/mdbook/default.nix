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
  inherit (lib'.flake.networking) mkSiteOptions;

  cfg = config.services.mdbook;

  siteRoot = pkgs.runCommand "mdbook-site" { nativeBuildInputs = cfg.packages; } ''
    cp -r ${cfg.src} src
    chmod -R u+w src
    mdbook build src --dest-dir "$out"
  '';
in
{
  options.services.mdbook = {
    enable = mkEnableOption "mdBook static site";

    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = types.bool;
      default = false;
    };

    src = mkOption {
      description = "Path to the mdBook project to build and serve.";
      type = types.path;
    };

    packages = mkOption {
      description = "Packages available while building the mdBook site (mdbook plus plugins).";
      type = types.listOf types.package;
      default = [
        pkgs.mdbook
        pkgs.mdbook-mermaid
        pkgs.mdbook-d2
        pkgs.mdbook-admonish
        pkgs.mdbook-graphviz
        pkgs.mdbook-pandoc
        pkgs.mdbook-pagecrypt
        pkgs.mdbook-toc
        pkgs.mdbook-rss-feed
      ];
      example = [
        pkgs.mdbook
        pkgs.mdbook-mermaid
        pkgs.mdbook-d2
        pkgs.mdbook-admonish
        pkgs.mdbook-graphviz
        pkgs.mdbook-pandoc
        pkgs.mdbook-pagecrypt
        pkgs.mdbook-toc
        pkgs.mdbook-rss-feed
      ];
    };

    site = mkSiteOptions {
      subdomain = "mdbook";
      inherit (config.networking) fqdnOrHostName localFqdn;
      description = "mdBook static documentation site.";
    };
  };

  config = mkIf (cfg.enable && !cfg.disableModule) {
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
