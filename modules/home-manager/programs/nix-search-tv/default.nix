{
  config,
  lib',
  ...
}:
let

  cfg = config.programs.nix-search-tv;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.nix-search-tv = {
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
