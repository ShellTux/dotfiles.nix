{
  config,
  lib',
  ...
}:
let

  cfg = config.programs.nixvim;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable { };
}
