{
  config,
  lib',
  ...
}:
let

  cfg = config.programs.ssh;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.ssh = {
      enableDefaultConfig = false;
    };
  };
}
