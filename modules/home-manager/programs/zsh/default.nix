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
  imports = [
    ./completionInit
    ./history
    ./initContent
    ./localVariables
    ./shellGlobalAliases
    ./syntaxHighlighting
  ];

  config = mkDefaultRecursiveIf cfg.enable {
    programs.zsh = {
      autocd = true;
      autosuggestion.enable = true;
      defaultKeymap = "emacs";
      dirHashes.docs = "$HOME/Documentos";
      dotDir = "${config.xdg.configHome}/zsh";
      enableCompletion = true;
    };
  };
}
