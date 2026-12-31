{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.console;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    console = {
      font = "ter-124b";
      packages = [
        pkgs.terminus_font
      ];
    };
  };
}
