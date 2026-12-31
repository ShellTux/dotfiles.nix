{
  config,
  lib,
  ...
}:
let
  inherit (lib) literalExpression mkOption types;

  cfg = config.services.ntfy-sh;
in
{
  imports = [
    ./disk-space
    ./ssh
  ];

  options.services.ntfy-sh.monitoring = {
    publishUrl = mkOption {
      type = types.str;
      default = cfg.site.href;
      defaultText = literalExpression "config.services.ntfy-sh.site.href";
      description = "Base URL of the ntfy server used to publish notifications.";
    };

    publishTokenSecret = mkOption {
      type = types.str;
      default = "services/ntfy-sh/publish-token";
      description = ''
        Name of the sops secret containing a single ntfy access token
        authorized to publish to the monitored topics.
      '';
    };
  };
}
