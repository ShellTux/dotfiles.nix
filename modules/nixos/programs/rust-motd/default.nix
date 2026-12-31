{
  config,
  lib,
  lib',
  pkgs,
  ...
}:
let
  inherit (builtins) mapAttrs;
  inherit (lib)
    filterAttrs
    getExe
    pipe
    ;
  inherit (lib'.flake) mkDefaultRecursiveIf;

  figlet = getExe pkgs.figlet;
  hostname = getExe pkgs.hostname;
  lolcat = getExe pkgs.lolcat;
  rust-motd = getExe pkgs.rust-motd;

  settingsFile = (pkgs.formats.toml { }).generate "rust-motd.toml" cfg.settings;
  motd = pkgs.writeShellScriptBin "motd" ''
    exec ${rust-motd} /etc/rust-motd/config.toml "$@"
  '';

  cfg = config.programs.rust-motd;
in
{
  config = mkDefaultRecursiveIf cfg.enable {
    programs.rust-motd = {
      order = [
        "uptime"
        "global"
        "service_status"
        "last_login"
        "memory"
        "filesystems"
        "load_avg"
        "banner"
      ];

      settings = {
        uptime.prefix = "Up";
        filesystems = mapAttrs (mount: _: mount) config.fileSystems;
        memory.swap_pos = "below";
        last_login = pipe config.users.users [
          (filterAttrs (_: userConfig: userConfig.isNormalUser))
          (mapAttrs (_: _: 3))
        ];
        load_avg.format = "Load (1, 5, 15 min.): {one:.02}, {five:.02}, {fifteen:.02}";
        banner = {
          color = "green";
          command = ''printf 'Servidor %s\n' "$(${hostname})" | ${figlet} -f slant | ${lolcat}'';
        };
      };
    };

    environment = {
      etc."rust-motd/config.toml".source = settingsFile;
      systemPackages = [ motd ];
    };
  };
}
