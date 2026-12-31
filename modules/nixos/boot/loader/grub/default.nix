{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (builtins) readFile;
  inherit (lib)
    concatStrings
    mkDefault
    pipe
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.boot.loader.grub;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    boot.loader.grub = {
      devices = mkDefault [ "nodev" ];
      default = "saved";
      extraEntries =
        pipe
          [
            ./40_custom
          ]
          [
            (map readFile)
            concatStrings
          ];
    };
  };
}
