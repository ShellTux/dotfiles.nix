{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursive;
in
{
  config = mkDefaultRecursive {
    programs.ssh = {
      agentTimeout = "1h";
      startAgent = !config.services.gnome.gcr-ssh-agent.enable;
    };
  };
}
