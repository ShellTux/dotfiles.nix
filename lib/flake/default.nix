args@{ lib, ... }:
let
  inherit (builtins)
    attrNames
    isAttrs
    isList
    listToAttrs
    readDir
    ;
  inherit (lib)
    filterAttrs
    isDerivation
    mapAttrs
    mkDefault
    mkIf
    mkMerge
    pipe
    ;

  mkDefaultRecursive =
    value:
    if isDerivation value then
      value
    else if isList value then
      value
    else if value ? _type then
      value
    else if isAttrs value then
      mapAttrs (_: mkDefaultRecursive) value
    else
      mkDefault value;

  mkDefaultRecursiveIf = condition: value: mkIf condition (mkDefaultRecursive value);

  mkMergeDefaultRecursive =
    cases:
    mkMerge (
      map (case: mkIf (case._case or false) (mkDefaultRecursive (removeAttrs case [ "_case" ]))) cases
    );

  mkMergeDefaultRecursiveIf = condition: cases: mkIf condition (mkMergeDefaultRecursive cases);

  dirsNames =
    dirPath:
    pipe dirPath [
      readDir
      (filterAttrs (_: type: type == "directory"))
      attrNames
    ];
in
pipe
  [
    ./fileSystems
    ./hyprland
    ./mkFlavourOption
    ./mkIfFlavour
    ./networking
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
  inherit
    mkDefaultRecursive
    mkDefaultRecursiveIf
    mkMergeDefaultRecursive
    mkMergeDefaultRecursiveIf
    dirsNames
    ;

  dirs =
    dirPath:
    pipe dirPath [
      dirsNames
      (map (name: "${dirPath}/${name}"))
    ];
}
