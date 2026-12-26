{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (lib)
    mkIf
    mkOption
    types
    ;
  inherit (lib'.flake) mkDefaultRecursive;

  cfg = config.programs.zsh;
in
{
  imports = [
    ./completionInit
    ./history
    ./initContent
    ./localVariables
    ./shellGlobalAliases
    ./syntaxHighlighting
  ];

  options.programs.zsh = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = types.bool;
      default = false;
    };
  };

  config = mkIf (cfg.enable && !cfg.disableModule) {
    programs.zsh = mkDefaultRecursive {
      autocd = true;
      autosuggestion.enable = true;
      defaultKeymap = "emacs";
      dirHashes.docs = "$HOME/Documentos";
      dotDir = "${config.xdg.configHome}/zsh";
      enableCompletion = true;
    };
  };
}
