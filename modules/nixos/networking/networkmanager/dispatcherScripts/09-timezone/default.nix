{
  curl,
  writeShellApplication,
}:
let
  inherit (builtins) readFile;
in
writeShellApplication {
  name = "09-timezone";

  runtimeInputs = [ curl ];

  text = readFile ./09-timezone.sh;
}
