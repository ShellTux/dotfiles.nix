{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib) mkOption mkIf;
  inherit (lib.types) bool;
  inherit (lib'.flake) mkDefaultRecursive;

  cfg = config.services.pipewire;
in
{
  imports = [
    ./extraConfig
  ];

  options.services.pipewire = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = bool;
      default = false;
    };
  };

  config = mkIf (cfg.enable && !cfg.disableModule) {
    services.pipewire = mkDefaultRecursive {
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse.enable = true;
    };

    environment.systemPackages = [
      pkgs.easyeffects
    ];
  };
}
