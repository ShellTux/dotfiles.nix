{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (builtins) filter map head;
  inherit (lib) pipe;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.openssh;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    services.openssh = {
      startWhenNeeded = true;
      ports = [ 22 ];

      settings = {
        AllowUsers = null;
        MaxAuthTries = 3;
        PasswordAuthentication = false;
        PermitRootLogin = "no";
        PerSourcePenalties = "crash:3600s authfail:3600s max:86400s";
        PrintMotd = true;
        PubkeyAuthentication = "yes";
        X11Forwarding = false;
      };
    };

    programs.rust-motd.settings.service_status.Sshd =
      pipe
        [
          config.systemd.sockets.sshd
          config.systemd.services."sshd@"
        ]
        [
          (filter ({ enable, ... }: enable))
          (map ({ name, ... }: name))
          head
        ];
  };
}
