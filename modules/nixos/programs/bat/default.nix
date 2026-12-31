{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (builtins) map;
  inherit (lib'.flake) mkDefaultRecursiveIf;
  inherit (pkgs) bat-extras;

  cfg = config.programs.bat;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.bat = {
      settings = {
        theme = "TwoDark";
        pager = "'less --RAW-CONTROL-CHARS --quit-if-one-screen --mouse'";
        # HACK: wrap spaces inside single quotes
        map-syntax = map (syntax: "'${syntax}'") [
          "*.ino:C++"
          ".ignore:Git Ignore"
          "aliasrc:Bourne Again Shell (bash)"
          "bash_profile:Bourne Again Shell (bash)"
          "bashrc:Bourne Again Shell (bash)"
          "*.conf:INI"
          "dunstrc:INI"
        ];
      };

      extraPackages = [
        bat-extras.batdiff
        bat-extras.batgrep
        bat-extras.batman
        bat-extras.batpipe
        bat-extras.batwatch
      ];
    };

    environment = {
      shellAliases = {
        bathelp = "bat --plain --language=help";
      };

      sessionVariables = {
        MANPAGER = "sh -c 'col --no-backspaces --spaces | bat --language man --plain'";
        MANROFFOPT = "-c";
      };
    };
  };
}
