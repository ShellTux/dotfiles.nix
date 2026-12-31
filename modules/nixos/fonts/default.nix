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
    fonts = {
      packages = [
        pkgs.font-awesome
        pkgs.jetbrains-mono
        pkgs.noto-fonts-cjk-sans

        pkgs.nerd-fonts.symbols-only
      ];
    };
  };
}
