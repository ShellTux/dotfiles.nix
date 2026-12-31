{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (builtins)
    concatStringsSep
    readFile
    replaceStrings
    toString
    ;
  inherit (lib)
    getExe
    literalExpression
    mkEnableOption
    mkIf
    mkOption
    types
    ;
  inherit (import ../lib.nix { inherit config lib pkgs; })
    mkMessageOptions
    priorityToInt
    publisher
    tokenPath
    ;

  cfg = config.services.ntfy-sh;
  mon = cfg.monitoring;

  mkJournalMonitor =
    {
      name,
      filter,
      jqFilter,
      message,
    }:
    pkgs.writeShellApplication {
      inherit name;

      runtimeInputs = [
        pkgs.bash
        pkgs.coreutils
        pkgs.jq
        config.systemd.package
        publisher
      ];

      runtimeEnv = {
        NTFY_URL = mon.publishUrl;
        NTFY_TOPIC = message.topic;
        NTFY_TITLE = message.title;
        NTFY_PRIORITY = toString (priorityToInt message.priority);
        NTFY_TAGS = concatStringsSep "," message.tags;
        NTFY_TOKEN_FILE = tokenPath;
        NTFY_PUBLISH = getExe publisher;
        NTFY_JOURNAL_GREP = filter;
      };

      text = replaceStrings [ "__JQ_FILTER__" ] [ jqFilter ] (readFile ./journal-monitor.sh);
    };

  acceptedLoginMonitor = mkJournalMonitor {
    name = "ntfy-ssh-accepted-login";
    filter = mon.sshAcceptedLogin.filter;
    jqFilter = ''
      select(.MESSAGE != null)
      | (.MESSAGE | capture("^Accepted (?<method>[^ ]+) for (?<user>[^ ]+) from (?<rhost>[^ ]+) port (?<port>[0-9]+)")) as $m
      | if $m then
          "Accepted \($m.method) SSH login for \($m.user) from \($m.rhost) port \($m.port)"
        else
          (.MESSAGE | gsub("[[:cntrl:]]+"; " "))
        end
    '';
    message = mon.sshAcceptedLogin;
  };

  attemptMonitor = mkJournalMonitor {
    name = "ntfy-ssh-attempt";
    filter = mon.journalSshAttempt.filter;
    jqFilter = ''
      select(.MESSAGE != null)
      | .MESSAGE
      | gsub("[[:cntrl:]]+"; " ")
    '';
    message = mon.journalSshAttempt;
  };

  mkJournalService =
    {
      description,
      monitor,
    }:
    {
      inherit description;

      wantedBy = [ "multi-user.target" ];
      bindsTo = [ "ntfy-sh.service" ];
      after = [
        "network-online.target"
        "ntfy-sh.service"
      ];
      wants = [ "network-online.target" ];

      serviceConfig = {
        Type = "simple";
        Restart = "always";
        RestartSec = "5s";
        NoNewPrivileges = true;
        ProtectHome = true;
        ProtectSystem = "strict";
        PrivateTmp = true;
        ExecStart = getExe monitor;
      };
    };
in
{
  options.services.ntfy-sh.monitoring = {
    sshAcceptedLogin = {
      enable = mkEnableOption "publishing accepted SSH logins from the journal";

      filter = mkOption {
        type = types.str;
        default = "^Accepted (publickey|password|keyboard-interactive|gssapi-with-mic|hostbased|none) for ";
        description = ''
          PCRE2 pattern passed to `journalctl --grep` to select accepted SSH login messages.
        '';
      };
    }
    // mkMessageOptions {
      topic = "ssh";
      title = "Successful SSH login on ${config.networking.fqdnOrHostName}";
      titleDefaultText = literalExpression ''"Successful SSH login on <hostname>"'';
      priority = 3;
      tags = [
        "key"
        "unlock"
      ];
    };

    journalSshAttempt = {
      enable = mkEnableOption "publishing SSH login attempts from the journal";

      filter = mkOption {
        type = types.str;
        default = "(Failed password|Invalid user|authentication failure|Too many authentication failures|maximum authentication attempts exceeded)";
        description = ''
          PCRE2 pattern passed to `journalctl --grep` to select SSH login attempt messages.
        '';
      };
    }
    // mkMessageOptions {
      topic = "ssh";
      title = "SSH login attempt on ${config.networking.fqdnOrHostName}";
      titleDefaultText = literalExpression ''"SSH login attempt on <hostname>"'';
      priority = 4;
      tags = [
        "warning"
        "lock"
      ];
    };
  };

  config = mkIf cfg.enable {
    sops.secrets = mkIf (mon.sshAcceptedLogin.enable || mon.journalSshAttempt.enable) {
      ${mon.publishTokenSecret} = { };
    };

    systemd.services = {
      ntfy-ssh-accepted = mkIf mon.sshAcceptedLogin.enable (mkJournalService {
        description = "Publish accepted SSH logins from the journal to ntfy";
        monitor = acceptedLoginMonitor;
      });

      ntfy-ssh-attempts = mkIf mon.journalSshAttempt.enable (mkJournalService {
        description = "Publish SSH login attempts from the journal to ntfy";
        monitor = attemptMonitor;
      });
    };

    programs.rust-motd.settings.service_status = {
      "Ntfy (ssh accepted)" =
        mkIf mon.sshAcceptedLogin.enable config.systemd.services.ntfy-ssh-accepted.name;
      "Ntfy (ssh attempts)" =
        mkIf mon.journalSshAttempt.enable config.systemd.services.ntfy-ssh-attempts.name;
    };
  };
}
