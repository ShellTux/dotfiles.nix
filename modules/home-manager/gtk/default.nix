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

  cfg = config.gtk;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    gtk = {
      gtk2.force = true;
      iconTheme = {
        name = "Papirus-Dark";
        package = mkDefault (
          pkgs.catppuccin-papirus-folders.override {
            flavor = "mocha";
            accent = "green";
          }
        );
      };
    };
  };
}
