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

  cfg = config.services.desktopManager.plasma6;
in
{
  options.services.desktopManager.plasma6 = {
    installPackages = mkOption rec {
      description = "Useful packages to install along side with plasma6";
      type = types.listOf types.package;
      default = [
        # KDE Utilities
        pkgs.kdePackages.discover # Optional: Software center for Flatpaks/firmware updates
        pkgs.kdePackages.kcalc # Calculator
        pkgs.kdePackages.kcharselect # Character map
        pkgs.kdePackages.kclock # Clock app
        pkgs.kdePackages.kcolorchooser # Color picker
        pkgs.kdePackages.kolourpaint # Simple paint program
        pkgs.kdePackages.ksystemlog # System log viewer
        pkgs.kdePackages.sddm-kcm # SDDM configuration module
        pkgs.kdiff3 # File/directory comparison tool
      ]
      ++ [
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
        pkgs.kdePackages.plasma-browser-integration
        pkgs.kdePackages.konsole
        pkgs.kdePackages.elisa
      ];
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    services.desktopManager.plasma6 = { };

    services = {
      displayManager.plasma-login-manager.enable = true;
    };

    environment = {
      plasma6.excludePackages = cfg.excludePackages;
      systemPackages = cfg.installPackages;
    };

  };
}
