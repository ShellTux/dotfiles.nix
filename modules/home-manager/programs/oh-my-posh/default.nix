{
  config,
  lib,
  lib',
  ...
}:
let
  inherit (builtins) readFile fromTOML;
  inherit (lib)
    getExe
    mkAfter
    mkOrder
    pipe
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.oh-my-posh;

  ttyInit = shell: ''
    if [ "$TERM" = "linux" ] || { [ "$XDG_SESSION_TYPE" = "tty" ] && [ -z "$SSH_CONNECTION" ]; }; then
      eval "$(${getExe cfg.package} init ${shell} --config ${config.xdg.configHome}/oh-my-posh/tty.toml)"
    fi
  '';
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.oh-my-posh = {
      enableBashIntegration = true;
      enableZshIntegration = true;

      settings = pipe ./oh-my-posh.toml [
        readFile
        fromTOML
      ];
    };

    xdg.configFile."oh-my-posh/tty.toml".source = ./oh-my-posh-tty.toml;

    programs = {
      zsh.initContent = mkOrder 1600 (ttyInit "zsh");
      bash.initExtra = mkAfter (ttyInit "bash");
    };
  };
}
