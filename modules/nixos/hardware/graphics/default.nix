{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib'.flake) mkMergeDefaultRecursiveIf;

  cfg = config.hardware.graphics;
in
{
  config = mkMergeDefaultRecursiveIf cfg.enable [
    {
      _case = config.hardware.cpu.brand == "intel";

      hardware.graphics = {
        extraPackages = [
          pkgs.intel-media-driver # For Broadwell (2014) or newer processors. LIBVA_DRIVER_NAME=iHD
          # pkgs.intel-ocl # Unfree
          pkgs.intel-vaapi-driver # For older processors. LIBVA_DRIVER_NAME=i965
        ];

        extraPackages32 = [ pkgs.pkgsi686Linux.intel-vaapi-driver ];
      };
    }
  ];
}
