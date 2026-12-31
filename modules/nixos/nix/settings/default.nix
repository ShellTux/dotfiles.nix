{
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursive;
in
{
  nix.settings = mkDefaultRecursive {
    experimental-features = [
      "flakes"
      "nix-command"
    ];
    auto-optimise-store = true;
  };
}
