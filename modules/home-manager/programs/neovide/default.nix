{
  config,
  lib',
  pkgs,
  ...
}:
let

  cfg = config.programs.neovide;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.neovide.settings.font.normal = [ "JetBrainsMono Nerd Font" ];
    home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  };
}
