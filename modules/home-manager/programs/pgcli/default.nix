{
  config,
  lib',
  ...
}:
let
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.pgcli;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.pgcli = {
      settings.main = {
        auto_suggest = true;
        keyword_casing = "upper";
        multi_line_mode = "psql";
        multi_line = true;
        null_string = "NULL";
        on_error = "STOP";
        pager = ''"less -SRXF"'';
        prompt = ''"\x1b[32m\u\x1b[33m@\x1b[31m\h\x1b[0m:\x1b[36m\d\x1b[0m> "'';
        qualify_columns = "if_more_than_one_table";
        row_limit = 1000;
        smart_completion = true;
        table_format = "fancy_grid";
        timing = true;
        vi = true;
      };
    };
  };
}
