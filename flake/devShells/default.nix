_: {
  perSystem =
    {
      config,
      inputs',
      pkgs,
      lib,
      ...
    }:
    let
      inherit (builtins) attrValues elem;
      inherit (pkgs) mkShell;
      inherit (lib) getExe filterAttrs pipe;

      additionalPackages = pipe config.packages [
        (filterAttrs (
          key: _value:
          (elem key [
            "dotfiles-check"
            "mknix"
            "repl"
            "vm"
            "wg-conf"
          ])
        ))
        attrValues
      ];

      onefetch = getExe pkgs.onefetch;
    in
    {
      devShells.default = mkShell {
        name = "dotfiles.nix";

        packages = [
          pkgs.age
          pkgs.authelia
          pkgs.entr
          pkgs.git-crypt
          pkgs.gitleaks
          pkgs.git-secrets
          pkgs.just
          pkgs.mdbook
          pkgs.mkdocs
          pkgs.nix-index
          pkgs.nix-inspect
          pkgs.nixos-rebuild
          pkgs.openssl
          pkgs.ripsecrets
          pkgs.simple-http-server
          pkgs.sops
          pkgs.ssh-to-age
          pkgs.tokei
          pkgs.trufflehog
          pkgs.yaml2nix
          pkgs.yq
        ]
        ++ [
          inputs'.home-manager.packages.home-manager
          inputs'.nh.packages.nh
          inputs'.nixos-anywhere.packages.nixos-anywhere
          inputs'.nix-unit.packages.nix-unit
        ]
        ++ additionalPackages
        ++ config.pre-commit.settings.enabledPackages;

        env = {
          NIX_SSHOPTS = "-t";
        };

        shellHook = ''
          echo 'Installing pre-commit hooks...'
          ${config.pre-commit.installationScript}
          export FLAKE='.' NH_FLAKE='.'
          ${onefetch} --no-bots
        '';
      };
    };
}
