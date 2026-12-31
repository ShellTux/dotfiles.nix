{
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursive;
in
{
  imports = [
    ./grub
  ];

  config = mkDefaultRecursive {
    boot.loader.timeout = 10;
  };
}
