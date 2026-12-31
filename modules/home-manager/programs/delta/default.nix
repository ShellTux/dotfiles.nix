{
  config,
  lib',
  ...
}:
let

  cfg = config.programs.delta;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.delta = {
      enableGitIntegration = true;

      options = {
        dark = true;
        light = false;
        navigate = true;
        line-numbers = true;
      };
    };
  };
}
