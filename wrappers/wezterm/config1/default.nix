{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib)
    concatStringsSep
    init
    last
    mkIf
    splitString
    toUpper
    ;

  inherit (config) flavour leader;

  leader-parts = splitString "+" leader;
  leader-key = last leader-parts;
  leader-mods = concatStringsSep "|" (map toUpper (init leader-parts));
in
mkIf (flavour == "config1") {
  runtimePkgs = [ pkgs.jetbrains-mono ];

  "wezterm.lua".path = ./wezterm.lua;

  luaInfo.leader = {
    key = if leader-key == "space" then " " else leader-key;
    mods = if leader-mods == "" then "NONE" else leader-mods;
    timeout_milliseconds = 1000;
  };
}
