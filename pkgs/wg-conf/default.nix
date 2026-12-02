{
  bat,
  coreutils,
  gawk,
  inetutils,
  iproute2,
  qrencode,
  wireguard-tools,
  writeShellApplication,
}:
let
  inherit (builtins) readFile;
in
writeShellApplication {
  name = "wg-conf";

  runtimeInputs = [
    bat
    coreutils
    gawk
    inetutils
    iproute2
    qrencode
    wireguard-tools
  ];

  text = readFile ./wg-conf.sh;
}
