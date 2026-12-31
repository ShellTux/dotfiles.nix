{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (lib) mkDefault;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.geoipupdate;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.geoipupdate.settings = {
      DatabaseDirectory = "/var/lib/GeoIP";
      LicenseKey = mkDefault { _secret = config.sops.secrets."services/geoipupdate/LicenseKey".path; };
      EditionIDs = [
        "GeoLite2-ASN"
        "GeoLite2-City"
        "GeoLite2-Country"
      ];
    };

    sops.secrets."services/geoipupdate/LicenseKey" = { };
  };
}
