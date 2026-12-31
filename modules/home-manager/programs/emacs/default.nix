{
  config,
  lib',
  pkgs,
  ...
}:
let

  cfg = config.programs.emacs;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.emacs = {
      package = pkgs.emacs-pgtk;
    };
  };
}
