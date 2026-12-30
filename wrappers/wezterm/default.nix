{ pkgs, lib, ... }:
let
  inherit (lib) mkOption;
  inherit (lib.types) str;
in
{
  imports = [
    ./none
    ./config1
  ];

  options = {
    leader = mkOption {
      type = str;
      default = "ctrl+space";
      example = "ctrl+b";
      description = "The prefix key for wezterm pane and tab management.";
    };
  };

  config = {
    runtimePkgs = [ pkgs.nerd-fonts.symbols-only ];

    # `wezterm-gui` is what desktop entries spawn, wrap it with the same flags.
    wrapperVariants = {
      wezterm-gui = { };
      wezterm-mux-server = { };
    };
  };
}
