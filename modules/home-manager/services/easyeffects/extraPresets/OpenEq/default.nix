{ inputs, lib, ... }:
let
  inherit (builtins) fromJSON readFile;
  inherit (lib) pipe;

  OpenEq = inputs.easyeffect-preset.outPath;
in
{
  services.easyeffects.extraPresets.OpenEq = pipe "${OpenEq}/OpenEQ + Loudness.json" [
    readFile
    fromJSON
  ];
}
