#!/usr/bin/env bash
set -euo pipefail

# Git merge driver for git-crypt encrypted files (*.crypt.*).
# See docs/git-crypt.md, "Merging".
#
# Git passes:
#   %O = merge base, %A = ours (also the result), %B = theirs, %P = path
#
# Two git-crypt quirks decide this design:
#   1. `git-crypt smudge` turns non-encrypted input into an EMPTY file while
#      exiting 0, so the encrypted/plain header is checked instead of the
#      exit status, and %A must always receive ciphertext.
#   2. git does NOT run the clean filter on merge-driver output, so anything
#      written to %A goes into history as-is: writing plaintext there would
#      leak the secret into a merge commit.
#
# On a clean merge the result is re-encrypted with git-crypt and git finishes
# on its own. On a conflict %A gets our ciphertext (git smudges it back to
# plaintext in the working tree, where it can be edited and re-encrypted by
# `git add`), and the decrypted view with conflict markers is parked outside
# the working tree, in $GIT_DIR/git-crypt-conflicts/<path>.

if [ "$#" -ne 4 ]; then
  echo "usage: $0 <base> <ours> <theirs> <path>" >&2
  exit 2
fi

base=$1
ours=$2
theirs=$3
path=$4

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

# Git's temp files have no name git-crypt would recognise, so decide from
# the header. Anything else is taken as plain (files from before git-crypt
# was set up can be plaintext).
is_encrypted() {
  head -c 16 "$1" | grep -q 'GITCRYPT'
}

decrypt() {
  local src=$1 dst=$2
  if is_encrypted "$src"; then
    # Wrong or missing key: git-crypt exits non-zero (or reports tampering).
    if ! git-crypt smudge <"$src" >"$dst"; then
      echo "git-crypt-merge-driver: cannot decrypt $src ($path) — is the repository unlocked?" >&2
      exit 1
    fi
  else
    cp "$src" "$dst"
  fi
}

decrypt "$base" "$workdir/base"
decrypt "$ours" "$workdir/ours"
decrypt "$theirs" "$workdir/theirs"

# Merge into a copy so the decrypted "ours" stays intact for the conflict
# path below.
cp "$workdir/ours" "$workdir/merged"
status=0
git merge-file "$workdir/merged" "$workdir/base" "$workdir/theirs" || status=$?

if [ "$status" -eq 0 ]; then
  git-crypt clean <"$workdir/merged" >"$ours"
  exit 0
fi

# Non-zero from merge-file is a conflict count; anything else is an error.
if [ "$status" -ge 128 ] || ! grep -q '^<<<<<<< ' "$workdir/merged"; then
  echo "git-crypt-merge-driver: git merge-file failed for $path (status $status)" >&2
  exit 1
fi

gitdir=$(git rev-parse --git-dir)
conflict="$gitdir/git-crypt-conflicts/$path"
mkdir -p "$(dirname "$conflict")"
cp "$workdir/merged" "$conflict"

# Leave our ciphertext in %A so git smudges it to plaintext in the working
# tree. A legacy plaintext blob there would be emptied by smudge, so write
# our side explicitly — always as ciphertext.
git-crypt clean <"$workdir/ours" >"$ours"

cat >&2 <<EOF
git-crypt-merge-driver: conflict in $path
  working tree: your version as plaintext — edit it directly
  decrypted view with markers: $gitdir/git-crypt-conflicts/$path
  resolve, then stage (git add re-encrypts with the clean filter):
    git add $path
  when done, shred the view: shred -u $gitdir/git-crypt-conflicts/$path
EOF
exit 1
