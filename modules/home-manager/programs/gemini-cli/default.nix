{
  config,
  lib',
  ...
}:
let

  cfg = config.programs.gemini-cli;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.gemini-cli = { };
  };
}
