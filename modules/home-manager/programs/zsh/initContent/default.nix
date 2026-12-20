{
  config,
  options,
  lib,
  pkgs,
  ...
}:
let
  inherit (builtins) concatStringsSep;
  inherit (lib)
    mkIf
    getExe
    mkBefore
    mkOrder
    mkAfter
    mkMerge
    mkOption
    ;
  inherit (lib.types) listOf str;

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

          bindkey -v
          KEYTIMEOUT=10
          bindkey -M viins '^x^e' edit-command-line
          bindkey -M vicmd '^x^e' edit-command-line
          bindkey -M vicmd 'v' edit-command-line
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

  config = mkIf (cfg.enable && !cfg.disableModule) {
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
