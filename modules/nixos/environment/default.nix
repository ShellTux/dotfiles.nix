{
  lib',
  pkgs,
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursive;
in
{
  config = mkDefaultRecursive {
    environment = {
      variables = {
        TERM = "screen-256color";
      };

      systemPackages = [
        pkgs.bat
        pkgs.btop
        pkgs.curl
        pkgs.htop
        pkgs.tldr
        pkgs.tmux
        pkgs.vim
      ];
    };
  };
}
