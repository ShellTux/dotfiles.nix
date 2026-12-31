{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.qt;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    qt = {
      platformTheme = "qtct";
      style.name = "kvantum";
    };
  };
}
