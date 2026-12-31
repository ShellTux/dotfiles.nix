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
    programs.tmux.plugins =
      let
        inherit (pkgs) tmuxPlugins;
      in
      [
        tmuxPlugins.catppuccin
        tmuxPlugins.vim-tmux-navigator
      ];
  };
}
