{
  config,
  options,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (builtins) concatStringsSep;
  inherit (lib)
    getExe
    mkBefore
    mkOrder
    mkAfter
    mkMerge
    mkOption
    ;
  inherit (lib.types) listOf str;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  fastfetch = getExe pkgs.fastfetch;

  cfg = config.programs.zsh;
in
{
  options.programs.zsh.init = {
    extraFirst = mkOption {
      description = "Early initialization";
      type = str;
      default = "";
    };

    extraBeforeCompInit = mkOption {
      description = "Before completion initialization";
      type = str;
      default = "";
    };

    extra = mkOption {
      description = "General configuration";
      type = listOf str;
      default = [
        ''
          autoload -Uz edit-command-line
          zle -N edit-command-line
          bindkey '^x^e' edit-command-line
        ''
        ''
          mkcd() {
            mkdir --parents -- "$1" && cd -- "$1"
          }
        ''
      ];
    };

    afterExtra = mkOption {
      description = "General configuration";
      type = str;
      default = ''
        ${fastfetch}
      '';
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    programs.zsh = {
      init.extra = options.programs.zsh.init.extra.default;

      initContent =
        let
          initExtraFirst = mkBefore cfg.init.extraFirst;
          initExtraBeforeCompInit = mkOrder 550 cfg.init.extraBeforeCompInit;
          initExtra = mkOrder 1000 (concatStringsSep "\n" cfg.init.extra);
          initAfterExtra = mkAfter cfg.init.afterExtra;
        in
        mkMerge [
          initExtraFirst
          initExtraBeforeCompInit
          initExtra
          initAfterExtra
        ];
    };
  };
}
