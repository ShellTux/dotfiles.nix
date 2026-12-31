{
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursive;
in
{
  config.nix.gc = mkDefaultRecursive {
    automatic = true;
    dates = "00:00";
    options = "--delete-older-than 7d";
  };
}
