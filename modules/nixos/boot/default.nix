{
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkDefault;
in
{
  imports = [
    ./loader
    ./plymouth
  ];

  config.boot = {
    kernelPackages = mkDefault pkgs.linuxPackages_latest;
    kernelParams = [
      "quiet"
      "splash"

      "boot.shell_on_fail"
      "loglevel=3"
      "rd.systemd.show_status=false"
      "rd.udev.log_level=3"
      "udev.log_priority=3"
    ];

    consoleLogLevel = mkDefault 0;
  };
}
