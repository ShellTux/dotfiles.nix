{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.starship;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.starship = {
      enableBashIntegration = true;
      enableTransience = true;
      settings = {
        add_newline = true;
        scan_timeout = 10;
        character.success_symbol = "[➜](bold green)";
        package.disabled = false;
      };
    };
  };
}
