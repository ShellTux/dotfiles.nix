{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib) mapAttrsToList;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  base16Scheme = colorscheme: "${pkgs.base16-schemes}/share/themes/${colorscheme}.yaml";

  cfg = config.stylix;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    assertions =
      let
        message = target: ''
          ${target} stylix qt target must be disabled when Plasma 6 is enabled:
          QT_STYLE_OVERRIDE=kvantum crashes plasmashell/kwin (black screen).
        '';
        plasma = config.services.desktopManager.plasma6.enable;
        hmUsers = config.home-manager.users or { };
      in
      [
        {
          assertion = !(plasma && (cfg.targets.qt.enable or false));
          message = message "NixOS:";
        }
      ]
      ++ mapAttrsToList (name: user: {
        assertion = !(plasma && (user.stylix.targets.qt.enable or false));
        message = message "home-manager user ${name}:";
      }) hmUsers;

    stylix = {
      base16Scheme = base16Scheme "catppuccin-mocha";

      homeManagerIntegration = {
        autoImport = false;
        followSystem = true;
      };
    };
  };
}
