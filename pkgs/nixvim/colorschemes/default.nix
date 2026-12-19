{ pkgs, ... }:
{
  colorschemes = {
    catppuccin.enable = true;
    dracula.enable = true;
    everforest.enable = true;
    gruvbox.enable = true;
    kanagawa.enable = true;
    nightfox = {
      enable = true;
      package = pkgs.vimPlugins.nightfox-nvim.overrideAttrs (old: {
        nvimSkipModules = (old.nvimSkipModules or [ ]) ++ [ "nightfox.lib.vim.init" ];
      });
    };
    nord.enable = true;
    onedark.enable = true;
    tokyonight.enable = true;
    vscode.enable = true;
  };
}
