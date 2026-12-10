{ coreutils, writeShellApplication }:
let
  inherit (builtins) readFile;
in
writeShellApplication {
  name = "mkshellnix";

  runtimeInputs = [ coreutils ];

  text = readFile ./mkshellnix.sh;
}
