{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursive;

  cfg = config.hardware.cpu;
in
{
  config = mkDefaultRecursive {
    hardware.cpu = {
      amd.updateMicrocode = cfg.brand == "amd";
      intel.updateMicrocode = cfg.brand == "intel";
    };
  };
}
