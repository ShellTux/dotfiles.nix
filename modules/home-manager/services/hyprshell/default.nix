{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.hyprshell;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.hyprshell = {
      # TODO
    };
  };
}
