#!/bin/sh
set -e

usage() {
  echo "Usage: $0"
  exit 1
}

for arg
do
  [ "$arg" = -h ] && usage
  [ "$arg" = --help ] && usage
done

cat > shell.nix <<'NIX'
{ pkgs ? import <nixpkgs> {} }:
pkgs.mkShell {
  packages = [
  ];

  shellHook = ''
    echo "Nix development shell ready."
  '';
}
NIX

echo "Created ./shell.nix"

cat > .envrc <<'ENVRC'
use nix
ENVRC

echo "Created ./.envrc"
