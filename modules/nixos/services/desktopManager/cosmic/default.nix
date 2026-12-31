{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib) mkOption types;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.desktopManager.cosmic;
in
{
  options.services.desktopManager.cosmic = {
    installPackages = mkOption rec {
      description = "Useful packages to install along side with cosmic";
      type = types.listOf types.package;
      default = [
        # Hardware/System Utilities (Optional)
        pkgs.kdePackages.isoimagewriter # Write hybrid ISOs to USB
        pkgs.kdePackages.partitionmanager # Disk and partition management
        pkgs.hardinfo2 # System benchmarks and hardware info
        pkgs.wayland-utils # Wayland diagnostic tools
        pkgs.wl-clipboard # Wayland copy/paste support
        pkgs.vlc # Media player
      ];
      example = default;
    };

    excludePackages = mkOption {
      description = "Useful packages to install along side with plasma6";
      type = types.listOf types.package;
      default = [ ];
      example = [
        pkgs.cosmic-edit
      ];
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    services.desktopManager.cosmic = { };

    services = {
      displayManager.cosmic-greeter.enable = true;
      system76-scheduler.enable = true;
    };

    environment = {
      cosmic.excludePackages = cfg.excludePackages;
      systemPackages = cfg.installPackages;
    };

  };
}
