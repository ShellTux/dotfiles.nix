{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.guix;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.guix = {
      storeDir = "/gnu/store";
      stateDir = "/gnu/var";

      gc = {
        enable = true;
        # https://guix.gnu.org/en/manual/en/html_node/Invoking-guix-gc.html
        extraArgs = [
          "--delete-generations=1m"
          "--free-space=10G"
          "--optimize"
        ];
      };
    };
  };
}
