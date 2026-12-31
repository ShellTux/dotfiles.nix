{
  lib,
  lib',
  ...
}:
let
  inherit (lib) mkForce;
  inherit (lib'.flake) mkDefaultRecursive;
in
{
  config = mkDefaultRecursive {
    # https://github.com/NixOS/nixpkgs/security/advisories/GHSA-m7pq-h9p4-8rr4
    systemd.shutdownRamfs.enable = mkForce false;
  };
}
