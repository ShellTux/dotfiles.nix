{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.networking.networkmanager;
in
{
  imports = [
    ./dispatcherScripts
  ];

  config = mkDefaultRecursiveIf cfg.enable {
    networking.networkmanager = {
      # TODO: Maybe don't default enable wifi powersave for desktop machines
      wifi.powersave = true;
      plugins = [
        pkgs.networkmanager-iodine
        pkgs.networkmanager-l2tp
        pkgs.networkmanager-openconnect
        pkgs.networkmanager-openvpn
        pkgs.networkmanager-ssh
        pkgs.networkmanager-strongswan
        pkgs.networkmanager-libreswan
      ];
    };
  };
}
