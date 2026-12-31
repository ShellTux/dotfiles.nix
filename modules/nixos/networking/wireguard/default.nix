{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (builtins) attrNames attrValues map;
  inherit (lib) pipe;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.networking.wireguard;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    networking = {
      nat = {
        enable = true;
        enableIPv6 = true;
        externalInterface = "eth0";
        internalInterfaces = attrNames cfg.interfaces;
      };

      firewall.allowedUDPPorts = pipe cfg.interfaces [
        attrValues
        (map ({ listenPort, ... }: listenPort))
      ];
    };

    environment.systemPackages = [
      pkgs.wireguard-tools
    ];
  };
}
