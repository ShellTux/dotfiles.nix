{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (builtins) elem;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  isInstalled = elem pkgs.wofi config.home.packages;

  cfg = config.programs.wofi;
in
{
  config = {
    programs.wofi = mkDefaultRecursiveIf (cfg.enable || isInstalled) {
      settings = {
        allow_images = true;
        gtk_dark = true;
        insensitive = true;
        location = "center";
      };
    };
  };
}
