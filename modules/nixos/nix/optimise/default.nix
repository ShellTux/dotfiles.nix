{
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursive;
in
{
  config.nix.optimise = mkDefaultRecursive {
    automatic = true;
    dates = [
      "12:00"
      "00:00"
    ];
  };
}
