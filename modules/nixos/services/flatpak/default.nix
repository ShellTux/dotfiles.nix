{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib) mkAfter;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.flatpak;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    environment = {
      systemPackages = [ pkgs.gnome-software ];
      sessionVariables.XDG_DATA_DIRS = mkAfter [
        "/var/lib/flatpak/exports/share"
        "$HOME/.local/share/flatpak/exports/share"
      ];
      profiles = [
        "/var/lib/flatpak/exports"
        "$HOME/.local/share/flatpak/exports"
      ];

    };
  };
}
