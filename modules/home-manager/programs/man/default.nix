{
  config,
  lib',
  ...
}:
let

  cfg = config.programs.man;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.man = {
      generateCaches = true;
    };
  };
}
