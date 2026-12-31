{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.tmux;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.tmux = {
      baseIndex = 1;
      clock24 = true;
      keyMode = "vi";
      shortcut = "space";
      terminal = "screen-256color";

      plugins = [
        pkgs.tmuxPlugins.sensible
        pkgs.tmuxPlugins.tokyo-night-tmux
        pkgs.tmuxPlugins.vim-tmux-navigator
      ];
    };
  };
}
