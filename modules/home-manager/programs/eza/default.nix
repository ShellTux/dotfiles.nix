{
  lib',
  config,
  ...
}:
let

  cfg = config.programs.eza;
  inherit (lib'.flake) mkDefaultRecursiveIf;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.eza = {
      git = true;
      icons = "auto";
      extraOptions = [
        "--across"
        "--color=auto"
        "--color-scale=all"
        "--group-directories-first"
        "--binary"
        "--group"
        "--header"
      ];
    };

    # xdg.configFile."eza/theme.yml".source = ./theme.yml;

    home.shellAliases = {
      tree = "eza --color=auto --color-scale all --icons --tree --git-ignore";
    };

  };
}
