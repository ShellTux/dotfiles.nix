{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.emacs;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.emacs = {
      client.enable = true;
      package = pkgs.emacs-pgtk;
      socketActivation.enable = true;
    };
  };
}
