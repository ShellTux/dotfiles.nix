{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib) mkDefault;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.nix;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    nix = {
      package = mkDefault pkgs.nix;

      settings = {
        experimental-features = [
          "flakes"
          "nix-command"
        ];
        extra-experimental-features = [ "pipe-operators" ];
      };
      gc = {
        automatic = true;
        options = "--delete-older-than 14d";
      };
    };
  };
}
