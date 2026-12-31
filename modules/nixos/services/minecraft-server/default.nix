{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.minecraft-server;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.minecraft-server = {
      eula = true;
      jvmOpts = "-Xms4096M -Xmx8192M -XX:+UseG1GC";
    };
  };
}
