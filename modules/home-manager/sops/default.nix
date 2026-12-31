{ config, lib', ... }:
let
  inherit (lib'.flake) mkDefaultRecursive;
in
{
  config = mkDefaultRecursive {
    sops.age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
  };
}
