#!/usr/bin/env bash
set -euo pipefail

# Git merge driver for sops-encrypted files.
# See docs/sops-key-management.md, "Resolve conflicts during merge or rebase".
#
# Git passes:
#   %O = merge base, %A = ours (also the result), %B = theirs, %P = path
#
# The three versions are decrypted, three-way merged as plain YAML and, on a
# clean merge, re-encrypted with the recipients from .sops.yaml. On conflict
# the plain text with conflict markers goes to $GIT_DIR/sops-conflicts/<path>,
# outside the working tree so it can never be staged by accident, while %A
# keeps our ciphertext: git reports the path as conflicted and nothing is lost.

if [ "$#" -ne 4 ]; then
  echo "usage: $0 <base> <ours> <theirs> <path>" >&2
  exit 2
fi

base=$1
ours=$2
theirs=$3
path=$4

# Admin key (needed to decrypt); override by exporting SOPS_AGE_KEY_CMD.
export SOPS_AGE_KEY_CMD=${SOPS_AGE_KEY_CMD:-sudo cat /var/lib/sops/age/admin.txt}

workdir=$(mktemp -d)

# Overwrite the decrypted copies before removing them when the driver exits
# (including Ctrl-C and kill). shred is best-effort: CoW filesystems, SSD
# wear-leveling, snapshots and backups may still hold the old blocks.
# shellcheck disable=SC2329
cleanup() {
  find "$workdir" -type f -exec shred -u {} + 2>/dev/null || true
  rm -rf "$workdir"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# Decrypt one version. Git's temp files have no extension, so the input type
# must be given explicitly. A file sops reports as encrypted must decrypt;
# failing loudly beats merging ciphertext. Anything else is taken as plain.
decrypt() {
  local src=$1 dst=$2 status
  if ! status=$(sops filestatus --input-type yaml "$src" 2>/dev/null); then
    echo "sops-merge-driver: cannot inspect $src ($path)" >&2
    exit 1
  fi
  if grep -q '"encrypted":true' <<<"$status"; then
    if ! sops decrypt --input-type yaml --output-type yaml "$src" >"$dst"; then
      echo "sops-merge-driver: cannot decrypt $src ($path)" >&2
      exit 1
    fi
  else
    cp "$src" "$dst"
  fi
}

decrypt "$base" "$workdir/base"
decrypt "$ours" "$workdir/ours"
decrypt "$theirs" "$workdir/theirs"

status=0
git merge-file "$workdir/ours" "$workdir/base" "$workdir/theirs" || status=$?

if [ "$status" -eq 0 ]; then
  sops encrypt --filename-override "$path" "$workdir/ours" >"$ours"
  exit 0
fi

# Non-zero from merge-file is a conflict count; anything else is an error.
if [ "$status" -ge 128 ] || ! grep -q '^<<<<<<< ' "$workdir/ours"; then
  echo "sops-merge-driver: git merge-file failed for $path (status $status)" >&2
  exit 1
fi

gitdir=$(git rev-parse --git-dir)
conflict="$gitdir/sops-conflicts/$path"
mkdir -p "$(dirname "$conflict")"
cp "$workdir/ours" "$conflict"

cat >&2 <<EOF
sops-merge-driver: conflict in $path
  plain text with conflict markers: $gitdir/sops-conflicts/$path
  resolve it, then re-encrypt and stage:
    sops encrypt --filename-override $path $gitdir/sops-conflicts/$path > $path
    git add $path
  when done, shred the plaintext: shred -u $gitdir/sops-conflicts/$path
EOF
exit 1
