{
  self,
  inputs,
  config,
  lib,
  withSystem,
  ...
}:
let
  inherit (builtins) pathExists;
  inherit (lib) optional;
  inherit (inputs) nixpkgs;
  inherit (inputs.home-manager.lib) homeManagerConfiguration;
  inherit (config.flake) homeManagerModules;

  lib' = self.lib;

  mkHome =
    {
      name,
      system,
      extraModules ? [ ],
      extraOverlays ? [ ],
      path ? ./${name},
    }:
    let
      overlays = [
        self.overlays.default
      ]
      ++ optional (self.overlays ? ${name}) self.overlays.${name}
      ++ extraOverlays;

      scratch = ./${name}/scratch.nix;
    in
    withSystem system (
      { inputs', self', ... }:
      homeManagerConfiguration {
        pkgs = import nixpkgs { inherit system overlays; };

        modules =
          extraModules
          ++ [
            homeManagerModules.default
            (
              { config, ... }:
              {
                sops.age.keyFile = "${config.xdg.configHome}/sops/age/home-${name}.txt";
              }
            )
            {
              nixpkgs = {
                inherit overlays;

                config.packageOverrides = _pkgs: {
                  small = import inputs.nixpkgs-small { inherit system overlays; };
                  stable = import inputs.nixpkgs-stable { inherit system overlays; };
                };
              };
            }
            path
          ]
          ++ optional (pathExists scratch) scratch;

        extraSpecialArgs = {
          inherit
            inputs
            inputs'
            lib'
            self
            self'
            system
            ;
        };
      }
    );

in
{
  flake.homeConfigurations = {
    luisgois = mkHome {
      name = "luisgois";
      system = "x86_64-linux";
    };

    dev = mkHome {
      name = "dev";
      system = "x86_64-linux";
    };

    # For Unit testing purposes
    test = mkHome {
      name = "test";
      system = "x86_64-linux";
    };
  };
}
