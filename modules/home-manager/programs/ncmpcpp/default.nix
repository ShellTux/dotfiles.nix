{
  config,
  lib',
  ...
}:
let

  cfg = config.programs.ncmpcpp;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  imports = [
    ./bindings
    ./settings
  ];

  config = mkDefaultRecursiveIf cfg.enable {
    programs.ncmpcpp = { };
  };
}
