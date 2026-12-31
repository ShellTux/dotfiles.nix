{
  config,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.virtualisation.libvirtd;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    virtualisation.libvirtd.qemu = {
      package = pkgs.qemu_kvm;
      swtpm.enable = true;
    };
  };
}
