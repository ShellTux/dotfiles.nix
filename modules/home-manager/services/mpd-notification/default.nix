{
  self',
  config,
  lib,
  lib',
  ...
}:
let
  inherit (lib)
    mkEnableOption
    getExe
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.services.mpd-notification;
in
{
  options.services.mpd-notification = {
    enable = mkEnableOption "Whether to enable mpd-notification";
  };

  config = mkDefaultRecursiveIf cfg.enable {
    services.mpd-notification = { };

    systemd.user.services.mpd-notification = {
      Unit = {
        Description = "MPD Notification";
        Requires = "dbus.socket";
        PartOf = "graphical-session.target";
        # Do not require any service here! We do rely on mpd OR network (for
        # a remote mpd instance). So let the user care.
        # We want to order after, though. This makes sure the resource is
        # available on start and mpd-notification can cleanly disconnect on
        # system shutdown.
        After = [
          "mpd.service"
          "network.target"
          "network-online.target"
          # Order after notification daemons to make sure it is stopped before.
          "dunst.service"
          "xfce4-notifyd.service"
        ];
        ConditionUser = "!@system";
      };

      Service = {
        Restart = "on-failure";
        ExecStart = getExe self'.packages.mpd-notification;
        TimeoutSec = 3;
      };

      Install = {
        WantedBy = [ "default.target" ];
      };
    };
  };
}
