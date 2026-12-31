{
  config,
  lib',
  pkgs,
  ...
}:
let

  cfg = config.programs.brave;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = {
    programs.brave = mkDefaultRecursiveIf cfg.enable {
      commandLineArgs = [
        "--ozone-platform-hint=auto"
      ];

      extensions = [
        pkgs.brave.extensions.augmented-steam
        pkgs.brave.extensions.bitwarden
        pkgs.brave.extensions.dark-reader
        pkgs.brave.extensions.DeArrow
        pkgs.brave.extensions.enhancer-for-youtube
        pkgs.brave.extensions.ff2mpv
        pkgs.brave.extensions.material-icons-for-github
        pkgs.brave.extensions.protondb-for-steam
        pkgs.brave.extensions.return-youtube-dislike
        pkgs.brave.extensions.search-by-image
        pkgs.brave.extensions.sponsorblock-for-youtube
        pkgs.brave.extensions.ublock-origin
        pkgs.brave.extensions.vimium
        pkgs.brave.extensions.xbrowsersync
        pkgs.brave.extensions.zotero-connector
      ];
    };
  };
}
