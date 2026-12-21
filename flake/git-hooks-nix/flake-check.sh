# shellcheck shell=bash
# Skip flake check when staged Nix changes are syntax-only.
#
# pre-commit passes the staged .nix files as arguments. For each file we
# compare the canonical parsed form of the HEAD and index versions. Nix's
# parser desugars syntax-only rewrites (comments, whitespace, dotted
# attrpaths, redundant parentheses, ...) into the same AST, so an identical
# parse cannot change behaviour. Anything else falls through to flake check.

set -euo pipefail

changed=0
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

for file in "$@"
do
  # New files have no HEAD version: always check them.
  if ! git cat-file -e "HEAD:$file" 2>/dev/null
  then
    changed=1
    break
  fi

  # Use one path for both versions so path literals resolve identically.
  if ! git show "HEAD:$file" > "$tmpdir/file.nix" 2>/dev/null
  then
    changed=1
    break
  fi

  if ! before=$(nix-instantiate --parse "$tmpdir/file.nix" 2>/dev/null)
  then
    changed=1
    break
  fi

  if ! git show ":$file" > "$tmpdir/file.nix" 2>/dev/null
  then
    changed=1
    break
  fi

  if ! after=$(nix-instantiate --parse "$tmpdir/file.nix" 2>/dev/null)
  then
    changed=1
    break
  fi

  if [[ "$before" != "$after" ]]
  then
    changed=1
    break
  fi
done

if (( changed == 0 ))
then
  printf '%s\n' "flake-check: staged Nix changes are syntax-only, skipping"
  exit 0
fi

nix flake check --all-systems --no-build || nix flake check --all-systems
