{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.nix-your-shell;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.nix-your-shell = {
      enableZshIntegration = true;
    };
  };
}
