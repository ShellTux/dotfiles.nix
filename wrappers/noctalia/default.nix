{
  pkgs,
  lib,
  ...
}:
let
  inherit (lib) mkOption;
  inherit (lib.types) path;
in
{
  imports = [
    ./none
    ./config1
  ];

  options = {
    configDir = mkOption {
      type = path;
      description = "Directory containing the Noctalia profile";
    };
  };

  config = {
    package = pkgs.noctalia;
  };
}
