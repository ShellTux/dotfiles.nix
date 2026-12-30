{ config, lib, ... }:
let
  inherit (lib) mkIf;

  cfg = config.flake.wrappers.wezterm;
in
mkIf cfg.enable {
  home.packages = [ cfg.package ];
}
