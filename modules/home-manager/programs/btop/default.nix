{
  config,
  lib',
  ...
}:
let

  cfg = config.programs.btop;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.btop = {
      settings = {
        proc_sorting = "cpu lazy";
        update_ms = 200;
        vim_keys = true;
      };
    };
  };
}
