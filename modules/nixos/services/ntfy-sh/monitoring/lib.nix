{
  config,
  lib,
  pkgs,
}:
let
  inherit (builtins) isInt readFile;
  inherit (lib) mkOption types;
  priorityType = types.oneOf [
    (types.ints.between 1 5)
    (types.enum [
      "max"
      "high"
      "default"
      "low"
      "min"
    ])
  ];

  priorityToInt =
    priority:
    if isInt priority then
      priority
    else
      {
        min = 1;
        low = 2;
        default = 3;
        high = 4;
        max = 5;
      }
      .${priority};

  mkMessageOptions =
    {
      topic,
      title,
      titleDefaultText,
      priority,
      tags,
    }:
    {
      topic = mkOption {
        type = types.str;
        default = topic;
        description = "ntfy topic to publish to.";
      };

      title = mkOption {
        type = types.str;
        default = title;
        defaultText = titleDefaultText;
        description = "Title of the ntfy notification.";
      };

      priority = mkOption {
        type = priorityType;
        default = priority;
        description = ''
          ntfy message priority: either 1-5 or a label (min, low, default, high, max).
        '';
      };

      tags = mkOption {
        type = types.listOf types.str;
        default = tags;
        description = "ntfy tags or emojis.";
      };
    };

  publisher = pkgs.writeShellApplication {
    name = "ntfy-publish";

    runtimeInputs = [
      pkgs.bash
      pkgs.curl
    ];

    text = readFile ./publish.sh;
  };

in
{
  inherit
    mkMessageOptions
    priorityToInt
    priorityType
    publisher
    ;

  tokenPath = config.sops.secrets.${config.services.ntfy-sh.monitoring.publishTokenSecret}.path;
}
