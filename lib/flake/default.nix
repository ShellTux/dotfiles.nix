args@{ lib, ... }:
let
  inherit (builtins) listToAttrs;
  inherit (lib)
    isAttrs
    isDerivation
    mapAttrs
    mkDefault
    pipe
    ;

  mkDefaultRecursive =
    value:
    if isDerivation value then
      value
    else if value ? _type then
      value
    else if isAttrs value then
      mapAttrs (_: mkDefaultRecursive) value
    else
      mkDefault value;
in
pipe
  [
    ./authelia
    ./caddy
    ./dirs
    ./dirsNames
    ./fileSystems
    ./firefox
    ./homepage-dashboard
    ./hyprland
    ./mkFlavourOption
    ./mkIfFlavour
    ./networking
    ./nginx
    ./restic
    ./sql
    ./systemd
  ]
  [
    (map (path: {
      name = baseNameOf path;
      value = import path args;
    }))
    listToAttrs
  ]
// {
  inherit mkDefaultRecursive;
}
