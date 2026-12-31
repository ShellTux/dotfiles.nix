{ config, lib', ... }:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.xdg.mimeApps;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    xdg.mimeApps = { };
  };
}
