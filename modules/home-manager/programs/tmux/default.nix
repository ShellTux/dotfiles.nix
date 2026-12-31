{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.tmux;
in
{
  imports = [
    ./plugins
    ./extraConfig
  ];

  config = mkDefaultRecursiveIf cfg.enable {
    programs.tmux = {
      baseIndex = 1;
      clock24 = true;
      escapeTime = 100;
      historyLimit = 10000;
      keyMode = "vi";
      mouse = true;
      prefix = "C-space";
      sensibleOnTop = true;
      terminal = "screen-256color";
    };
  };
}
