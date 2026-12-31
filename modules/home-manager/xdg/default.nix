{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (lib) mkOption types;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.xdg;
in
{
  imports = [
    ./mimeApps
    ./userDirs
  ];

  options.xdg = {
    srcHome = mkOption {
      description = "Path to own source repos";
      type = types.str;
      default = "${config.home.homeDirectory}/.local/src";
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    xdg = {
      userDirs.enable = true;
      mimeApps.enable = true;
    };
  };
}
