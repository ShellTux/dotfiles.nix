{ lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  imports = [
    ./graphics
    ./cpu
  ];

  options.hardware = {
    cpu.brand = mkOption {
      description = "Cpu Brand";
      type = types.enum [
        "intel"
        "amd"
      ];
      default = null;
    };

    gpu.brand = mkOption {
      description = "Gpu Brand";
      type = types.enum [
        "amd"
        "intel"
        "nvidia"
      ];
      default = null;
    };
  };
}
