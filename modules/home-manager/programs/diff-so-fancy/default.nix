{
  config,
  lib',
  ...
}:
let

  cfg = config.programs.diff-so-fancy;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.diff-so-fancy = {
      enableGitIntegration = true;

      settings = {
        changeHunkIndicators = true;
        markEmptyLines = true;
        rulerWidth = 80;
        useUnicodeRuler = true;
      };
    };
  };
}
