{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;
  inherit (lib'.flake.networking) mkSiteOptions;

  cfg = config.services.stirling-pdf;
in
{
  options.services.stirling-pdf = {
    site = mkSiteOptions {
      subdomain = "pdf";
      inherit (config.networking) fqdnOrHostName localFqdn;
      description = "Stirling PDF is a powerful, open-source PDF editing platform.";
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    services.stirling-pdf = {
      environment = {
        INSTALL_BOOK_AND_ADVANCED_HTML_OPS = "true";
        SERVER_PORT = 9381;
      };
    };

    # TODO: caddy virtualHosts, homepage-dashboard template
  };
}
