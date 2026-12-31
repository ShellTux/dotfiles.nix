{
  bash,
  coreutils,
  jq,

  publisher,

  writeShellApplication,
}:
let
  inherit (builtins) readFile;
in
writeShellApplication {
  name = "ntfy-low-disk-space";

  runtimeInputs = [
    bash
    coreutils
    jq
    publisher
  ];

  text = readFile ./disk-space-check.sh;
}
