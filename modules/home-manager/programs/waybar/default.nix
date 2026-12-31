{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (builtins) readFile;
  inherit (lib) mkAfter;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.waybar;
in
{
  imports = [
    ./settings
  ];

  config = mkDefaultRecursiveIf cfg.enable {
    programs.waybar = {
      style = mkAfter (readFile ./style.css);
    };
  };
}
