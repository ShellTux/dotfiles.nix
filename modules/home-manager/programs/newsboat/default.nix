{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (builtins) map readFile concatStringsSep;
  inherit (lib)
    pipe
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.newsboat;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.newsboat = {
      autoReload = true;
      reloadTime = 15;

      extraConfig =
        pipe
          [
            ./extra-config
            ./vim
            ./highlights
            ./macros
          ]
          [
            (map readFile)
            (concatStringsSep "\n")
          ];
    };
  };
}
