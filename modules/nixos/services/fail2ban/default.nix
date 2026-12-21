{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (lib) mkIf mkOption;
  inherit (lib.types) bool;
  inherit (lib'.flake.systemd) serviceName;

  cfg = config.services.fail2ban;
in
{
  options.services.fail2ban = {
    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = bool;
      default = false;
    };
  };

  config = mkIf (cfg.enable && !cfg.disableModule) {
    services.fail2ban = {
      maxretry = 5;
      ignoreIP = [
        # Whitelist some subnets
        "10.0.0.0/8"
        "172.16.0.0/12"
        "192.168.0.0/16"
        # "8.8.8.8" # whitelist a specific IP
        # "nixos.wiki" # resolve the IP via DNS
      ];
      bantime = "24h"; # Ban IPs for one day on the first ban
      bantime-increment = {
        enable = true; # Enable increment of bantime after each violation
        formula = "ban.Time * math.exp(float(ban.Count+1)*banFactor)/math.exp(1*banFactor)";
        maxtime = "168h"; # Do not ban for more than 1 week
        overalljails = true; # Calculate the bantime based on all the violations
      };
    };

    programs.rust-motd.settings.service_status.Fail2Ban = serviceName config.systemd.services.fail2ban;
  };
}
