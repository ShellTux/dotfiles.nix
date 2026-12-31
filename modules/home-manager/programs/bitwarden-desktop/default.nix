{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (lib)
    literalExpression
    mkEnableOption
    mkIf
    mkOption
    types
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  cfg = config.programs.bitwarden-desktop;
in
{
  options.programs.bitwarden-desktop = {
    enable = mkEnableOption "Whether to enable bitwarden-desktop";

    sshAgent = {
      enable = mkOption {
        description = "Whether to use Bitwarden Desktop as the SSH agent.";
        type = types.bool;
        default = false;
      };

      socket = mkOption {
        description = "Path to the Bitwarden Desktop SSH agent socket.";
        type = types.str;
        default = "${config.home.homeDirectory}/.bitwarden-ssh-agent.sock";
        defaultText = literalExpression ''"''${config.home.homeDirectory}/.bitwarden-ssh-agent.sock"'';
      };
    };
  };

  config = mkDefaultRecursiveIf cfg.enable {
    programs.bitwarden-desktop = { };

    home.packages = [ pkgs.bitwarden-desktop ];

    home.sessionVariables = mkIf cfg.sshAgent.enable {
      SSH_AUTH_SOCK = cfg.sshAgent.socket;
    };
  };
}
