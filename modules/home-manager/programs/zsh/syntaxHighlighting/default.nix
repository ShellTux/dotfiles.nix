{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.zsh;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.zsh.syntaxHighlighting = {
      enable = true;
      highlighters = [
        "main"
        "brackets"
        "pattern"
        "regexp"
      ];
      patterns = {
        "rm -rf *" = "fg=white,bold,bg=red";
      };
      styles = {
        comment = "fg=black,bold";
      };
    };
  };
}
