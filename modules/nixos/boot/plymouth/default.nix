{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.boot.plymouth;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    boot.plymouth = {
      theme = "bgrt";
      themePackages = [
        pkgs.nixos-bgrt-plymouth
        pkgs.catppuccin-plymouth
      ];
    };
  };
}
