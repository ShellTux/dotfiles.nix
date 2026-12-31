{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.pipewire;
in
{
  imports = [
    ./extraConfig
  ];

  config = mkDefaultRecursiveIf cfg.enable {
    services.pipewire = {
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
