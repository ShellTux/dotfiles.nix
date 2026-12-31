{
  lib,
  ...
}:
let
  inherit (lib) genAttrs;
in
{
  imports = [
    ./config
    ./bindings
    ./profiles
    ./scripts
  ];

  config = {
    xdg.mimeApps.defaultApplications = genAttrs [
      "video/mp4"
      "video/webm"
      "video/x-matroska"
      "video/x-msvideo"
    ] (_: "mpv.desktop");
  };
}
