{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.pipewire;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.pipewire.extraConfig.pipewire."92-low-latency" = {
      context.properties.default.clock = {
        rate = 48000;
        quantum = 32;
        min-quantum = 32;
        max-quantum = 32;
      };
    };
  };
}
