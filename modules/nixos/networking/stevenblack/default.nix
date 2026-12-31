{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.networking.stevenblack;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    networking.stevenblack = {
      block = [
        "fakenews"
        "gambling"
      ];
    };
  };
}
