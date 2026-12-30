# Managing git-crypt files (`*.crypt.*`)

Some files in this repository hold values that are not secrets in the sops
sense but should not be readable from a bare clone: hardware
configuration, wireguard interfaces, account lists, ssh settings. They are
encrypted at rest with [git-crypt](https://github.com/AGitBoy/git-crypt)
and named `*.crypt.*` so they are easy to spot.

## Principles

- Encryption is driven by `.gitattributes`:
  `*.crypt.* filter=git-crypt diff=git-crypt merge=gitcrypt`. The **filter**
  keeps ciphertext in git and plaintext in the working tree; **diff** shows
  decrypted diffs; **merge** selects `scripts/git-crypt-merge-driver.sh`.
- The symmetric key lives only inside this clone, in
  `.git/git-crypt/keys/default`. It is never committed and never leaves the
  machine — share it out of band (see "Key distribution").
- git-crypt is *not* sops: there is no `.git-crypt` directory in the
  repository, no per-file recipients, no re-keying. One key per clone,
  every `*.crypt.*` file encrypted with it.

## Key locations

| Path | What it is |
| --- | --- |
| `.git/git-crypt/keys/default` | The clone's symmetric key. git-crypt 0.8 reads only this location. |
| `.git/crypt/key` | Legacy location from older git-crypt versions. May exist as an identical copy; hiding the modern file breaks decryption, so treat the legacy one as a leftover, not a backup. |
| `.git/config` (`filter.git-crypt.*`, `diff.git-crypt.textconv`) | Filter wiring installed by `git-crypt init` / `git-crypt unlock`. Clone-local, not versioned. |

Neither key file is tracked (`git ls-files` shows nothing for them), so a
fresh clone starts **locked**: smudge fails with
`git-crypt: Error: Unable to open key file - have you unlocked/initialized
this repository yet?`.

## Unlocking a fresh clone

```sh
git-crypt unlock /path/to/exported-key-file
git-crypt status   # should list *.crypt.* files as "encrypted"
```

`git-crypt status -e` shows only encrypted files; `git-crypt status -u`
only unencrypted ones (use it to spot a file that lost its attribute).

## Key distribution

- Export a copy of the key for a new machine (never commit the output):
  ```sh
  git-crypt export-key /tmp/dotfiles.key
  ```
  and transfer it out of band; on the new clone run
  `git-crypt unlock /tmp/dotfiles.key`, then shred the key file.
- Add a GPG collaborator instead of copying the symmetric key:
  `git-crypt add-gpg-user <USERID>`.
- To go the other way (re-encrypt the working tree so git-crypt can be
  removed): `git-crypt lock`.

## Merging

### With the merge driver (recommended)

Register it once per clone — git config is not versioned:

```sh
just setup-merge-drivers   # configures both the sops and git-crypt drivers
```

`.gitattributes` already selects `merge=gitcrypt`, so merges and rebases
then resolve `*.crypt.*` files automatically:

1. The driver decrypts base/ours/theirs, runs `git merge-file` on the
   plaintext, and **re-encrypts the result** before handing it back to git.
2. On a clean merge git finishes on its own: the commit is ciphertext, the
   working tree is plaintext, `git status` stays clean.
3. On a conflict:
   - your version stays in the working tree **as plaintext** — edit it
     directly, no decrypt step;
   - the decrypted view with conflict markers is parked outside the
     working tree at `.git/git-crypt-conflicts/<path>`;
   - stages 1/2/3 remain ciphertext, as usual.
4. Resolve, then stage — `git add` runs the clean filter and re-encrypts:
   ```sh
   git add hosts/ra/hardware.crypt.nix
   git merge --continue   # or: git rebase --continue / git commit
   ```
5. Shred the parked plaintext when done:
   ```sh
   shred -u .git/git-crypt-conflicts/hosts/ra/hardware.crypt.nix
   ```

Notes:

- The driver's decrypted temp copies are overwritten with `shred` and
  deleted when it exits (Ctrl-C and `kill` included). Best-effort only:
  CoW filesystems, SSD wear-leveling, snapshots and backups may still hold
  the old blocks.
- The driver must never write plaintext to git's merge result: git does
  **not** run the clean filter on merge-driver output, so plaintext there
  would be committed as-is. It also must not leave plaintext in the
  working tree file on conflict: `git-crypt smudge` silently turns
  non-encrypted input into an *empty* file (exit 0). Both traps are why
  the driver always writes ciphertext back.
- If `.gitattributes` names the driver but `just setup-merge-drivers` has
  not been run in a clone, git falls back to its default behaviour: a
  "Cannot merge binary files" conflict with your side in the working tree.
  Nothing breaks; you just resolve manually (below).

### Without the driver

1. Your side is already in the working tree as plaintext (git keeps %A).
2. Look at their side decrypted:
   ```sh
   git show :3:hosts/ra/hardware.crypt.nix | git-crypt smudge
   ```
   (`:2:` is your side, `:1:` the merge base.)
3. Edit the working tree file until it is what you want.
4. Stage — `git add` re-encrypts:
   ```sh
   git add hosts/ra/hardware.crypt.nix
   git merge --continue
   ```
5. Shred any decrypted scratch copies you made in `/tmp`.

## Failure modes

| Symptom | Cause |
| --- | --- |
| `git-crypt: Error: Unable to open key file` | Clone not unlocked, or the key file was moved/deleted. Run `git-crypt status`. |
| `git-crypt: error: encrypted file has been tampered with!` | Wrong key for this repository (e.g. a key exported from a different repo). |
| `git-crypt: Warning: file not encrypted` during smudge | The input was plaintext: either the file predates git-crypt, or something wrote plaintext where ciphertext belongs. Check `git-crypt status -u`. |
| Driver: `cannot decrypt ... is the repository unlocked?` | The merge aborted loudly before writing anything; unlock and retry. |

Never `git add` a decrypted copy under a name outside the `*.crypt.*`
pattern (e.g. a `.plain` suffix), and never disable `filter.git-crypt.required`:
both would commit plaintext to history.
