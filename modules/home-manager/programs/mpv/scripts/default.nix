{
  config,
  lib',
  pkgs,
  ...
}:
let

  cfg = config.programs.mpv;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.mpv.scripts =
      let
        inherit (pkgs) mpvScripts;
      in
      [
        mpvScripts.mpris
        mpvScripts.mpv-cheatsheet-ng
        mpvScripts.mpv-playlistmanager
        mpvScripts.quality-menu
        mpvScripts.thumbfast
        mpvScripts.uosc
        mpvScripts.videoclip
        mpvScripts.webtorrent-mpv-hook
      ];
  };
}
