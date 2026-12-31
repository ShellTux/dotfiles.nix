{
  config,
  lib',
  ...
}:
let

  cfg = config.programs.khal;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.khal = {
      settings = {
        default = {
          default_event_duration = "30m";
          highlight_event_days = true;
          timedelta = "5d";
        };

        view = {
          frame = "color";
          theme = "dark";
          event_view_always_visible = true;
          dynamic_days = false;
          min_calendar_display = 2;
        };
      };
    };
  };
}
