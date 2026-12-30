{ lib, config, ... }:
let
  inherit (lib) mkIf;
in
mkIf (config.flavour == "none") {
  # Stock wezterm config, with the wrapper's `theme` (if any) applied on top.
  "wezterm.lua".content = ''
    local info = require 'nix-info'
    local theme = info.theme or {}
    info.theme = nil
    for key, value in pairs(theme) do
      info[key] = value
    end
    return info
  '';
}
