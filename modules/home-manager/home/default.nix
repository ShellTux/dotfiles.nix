{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (lib) mkOption types;
  inherit (lib'.flake) mkDefaultRecursive;
in
{
  imports = [
    ./sessionVariables
    ./shellAliases
  ];

  options.home = {
    disableAliases = mkOption {
      description = "Which aliases to disable";
      type = types.listOf types.str;
      default = [ ];
      example = [ "progress" ];
    };

    disableVariables = mkOption {
      description = "Which variables to disable";
      type = types.listOf types.str;
      default = [ ];
      example = [ "MANPAGER" ];
    };
  };

  config.home = mkDefaultRecursive {
    stateVersion = "26.05";
    homeDirectory = "/home/${config.home.username}";
  };
}
