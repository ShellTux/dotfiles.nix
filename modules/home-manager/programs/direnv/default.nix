{
  config,
  lib',
  ...
}:
let

  cfg = config.programs.direnv;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.direnv = {
      config.global.hide_env_diff = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };
  };
}
