{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (lib) mkIf mkOption types;
  inherit (lib'.flake) mkDefaultRecursive;

  cfg = config.programs.nix-search-tv;
in
{
  options.programs.nix-search-tv = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = types.bool;
      default = false;
    };
  };

  config = mkIf (cfg.enable && !cfg.disableModule) {
    programs.nix-search-tv = mkDefaultRecursive {
      settings = {
        indexes = [
          "nixpkgs"
          "nixos"
          "home-manager"
          "nur"
          "noogle"
        ];

        experimental = {
          render_docs_indexes = {
            nvf = "https://notashelf.github.io/nvf/options.html";
          };
        };
      };
    };
  };
}
