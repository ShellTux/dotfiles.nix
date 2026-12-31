{
  config,
  lib',
  ...
}:
let

  cfg = config.programs.fd;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.fd = {
      ignores = [
        ".git/"
        "*.bak"
      ];
    };
  };
}
