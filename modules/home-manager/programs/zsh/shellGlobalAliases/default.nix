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
    programs.zsh.shellGlobalAliases = {
      G = "| grep";
      help = "--help 2>&1 | bat --language=help --style=plain";
      UUID = "$(uuidgen | tr -d \\n)";
    };
  };
}
