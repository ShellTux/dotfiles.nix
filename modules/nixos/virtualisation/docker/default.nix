{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib) mkForce;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.virtualisation.docker;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    virtualisation.docker = {
      enableOnBoot = false;

      autoPrune = {
        enable = true;
        dates = "quarterly";
      };

      rootless.enable = mkForce false;
    };

    environment.systemPackages = [
      pkgs.docker-client
    ];
  };
}
