{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.nh;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.nh = {
      flake = "github:ShellTux/dotfiles.nix";

      clean.enable = !config.nix.gc.automatic;
    };
  };
}
