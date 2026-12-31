{
  config,
  lib',
  inputs',
  ...
}:
let

  cfg = config.programs.nh;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.nh = {
      flake = "github:ShellTux/dotfiles.nix";
      package = inputs'.nh.packages.nh;
    };
  };
}
