_: {
  perSystem =
    { pkgs, lib, ... }:
    let
      inherit (lib) getExe pipe;

      gitleaks = getExe pkgs.gitleaks;
    in
    {
      pre-commit.settings.hooks = {
        nixfmt.enable = true;
        deadnix.enable = true;
        statix.enable = true;
        shellcheck = {
          enable = true;
          excludes = [
            "^pkgs/mknix/completions/"
            ".envrc"
          ];
        };
        # pre-commit-ensure-sops.enable = true;
        # ripsecrets.enable = true;
        # trufflehog.enable = true;

        gitleaks-docker = {
          enable = false;

          name = "Detect hardcoded secrets";
          description = "Detect hardcoded secrets using Gitleaks";
          entry = "gitleaks git --pre-commit --redact --staged --verbose";
          language = "docker_image";
          pass_filenames = false;
        };

        gitleaks-system = {
          enable = true;

          name = "Detect hardcoded secrets";
          description = "Detect hardcoded secrets using Gitleaks";
          entry = "${gitleaks} git --pre-commit --redact --staged --verbose";
          language = "system";
          pass_filenames = false;
        };

        flake-check = {
          enable = true;

          name = "flake check";
          description = "Run nix flake check when staged Nix files change";

          files = "\\.nix$";

          entry =
            pipe
              {
                name = "flake-check";
                runtimeInputs = [ pkgs.nix ];
                text = ''
                  nix flake check --all-systems --no-build || nix flake check --all-systems
                '';
              }
              [
                pkgs.writeShellApplication
                getExe
              ];

          language = "system";
          pass_filenames = false;
        };

      };
    };
}
