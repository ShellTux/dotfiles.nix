{
  self,
  inputs,
  config,
  lib,
  withSystem,
  ...
}:
let
  inherit (builtins) attrValues pathExists;
  inherit (lib) optional;
  inherit (inputs.nixpkgs.lib) nixosSystem;
  inherit (config.flake) nixosModules homeManagerModules;

  profiles = import "${self}/profiles";
  lib' = self.lib;

  mkHost =
    {
      name,
      system,
      extraProfiles ? [ profiles.system.core ],
      extraModules ? [ ],
      extraSpecialArgs ? { },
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
      {
        inputs',
        self',
        ...
      }:
      nixosSystem {
        modules =
          extraProfiles
          ++ extraModules
          ++ [
            nixosModules.default

            {
              sops.age.keyFile = "/var/lib/sops/age/host-${name}.txt";

              networking.hostName = name;

              nixpkgs = {
                inherit overlays;

                config.packageOverrides = _pkgs: {
                  small = import inputs.nixpkgs-small { inherit system overlays; };
                  stable = import inputs.nixpkgs-stable { inherit system overlays; };
                };

                hostPlatform = system;
              };

              home-manager = {
                useUserPackages = true;

                sharedModules = attrValues homeManagerModules ++ [
                  {
                    nixpkgs = {
                      inherit overlays;

                      config.packageOverrides = _pkgs: {
                        small = import inputs.nixpkgs-small { inherit system overlays; };
                        stable = import inputs.nixpkgs-stable { inherit system overlays; };
                      };
                    };
                  }
                ];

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
              };
            }

            path
          ]
          ++ optional (pathExists scratch) scratch;

        specialArgs = {
          inherit
            inputs
            inputs'
            self
            self'
            system
            lib'
            ;
        }
        // extraSpecialArgs;
      }
    );
in
{
  flake.nixosConfigurations = {

    laptop = mkHost {
      name = "laptop";
      system = "x86_64-linux";
      extraProfiles = [
        profiles.system.laptop
        (profiles.locale "pt")
      ];
    };

    ra = mkHost {
      name = "ra";
      system = "x86_64-linux";
      extraProfiles = [
        (profiles.locale "pt")
      ];
    };

    freya = mkHost {
      name = "freya";
      system = "x86_64-linux";
      extraProfiles = [
        (profiles.locale "pt")
      ];
    };

    hera = mkHost {
      name = "hera";
      system = "x86_64-linux";
      extraProfiles = [
        (profiles.locale "pt")
      ];
    };

    # For Unit testing purposes
    test = mkHost {
      name = "test";
      system = "x86_64-linux";
    };

  };
}
