{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (builtins) readFile;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.vim;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.vim = {
      settings = {
        background = "dark";
        expandtab = true;
        ignorecase = true;
        number = true;
        relativenumber = false;
        shiftwidth = 4;
        smartcase = true;
        tabstop = 4;
      };

      extraConfig = readFile ./extra-config.vim;

      plugins = [
        pkgs.vimPlugins.auto-pairs
        pkgs.vimPlugins.vim-airline
      ];
    };
  };
}
