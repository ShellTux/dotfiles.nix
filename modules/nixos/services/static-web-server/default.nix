{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.static-web-server;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.static-web-server = {
      root = ./templates/default;
    };

    networking.firewall.allowedTCPPorts = [ 8787 ];
  };
}
