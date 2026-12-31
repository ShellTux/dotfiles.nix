{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.dnsmasq;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.dnsmasq = { };

    networking.firewall = {
      allowedTCPPorts = [ 53 ];
      allowedUDPPorts = [ 53 ];
    };
  };
}
