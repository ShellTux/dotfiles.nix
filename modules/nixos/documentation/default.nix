{
  config,
  lib',
  pkgs,
  inputs,
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.documentation;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    documentation = {
      dev.enable = true;
      doc.enable = true;
      info.enable = true;
      man = {
        enable = true;
        cache.enable = true;
        man-db.enable = true;
      };
      nixos = {
        enable = true;
        # Bare path modules would be treated as nixpkgs modules by the split docs build
        extraModules = [
          {
            imports = [
              inputs.self.nixosModules.custom
              inputs.disko.nixosModules.disko
              inputs.home-manager.nixosModules.home-manager
              inputs.nix-index-database.nixosModules.nix-index
              inputs.nur.modules.nixos.default
              inputs.sops-nix.nixosModules.sops
            ];
          }
        ];
      };
    };

    environment.systemPackages = [
      pkgs.man
      pkgs.man-db
      pkgs.man-pages
      pkgs.man-pages-posix
    ];
  };
}
