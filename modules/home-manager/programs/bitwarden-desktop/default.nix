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
    mkMerge
    mkOption
    types
    ;
  inherit (lib'.flake) mkDefaultRecursive;

  cfg = config.programs.bitwarden-desktop;
in
{
  options.programs.bitwarden-desktop = {
    enable = mkEnableOption "Whether to enable bitwarden-desktop";

    disableModule = mkOption {
      description = "Whether to disable this module configuration";
      type = types.bool;
      default = false;
    };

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

  config = mkIf (cfg.enable && !cfg.disableModule) (mkMerge [
    {
      programs.bitwarden-desktop = mkDefaultRecursive { };

      home.packages = [ pkgs.bitwarden-desktop ];
    }

    (mkIf cfg.sshAgent.enable {
      home.sessionVariables.SSH_AUTH_SOCK = cfg.sshAgent.socket;
    })
  ]);
}
