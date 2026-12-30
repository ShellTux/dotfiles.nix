# Managing sops keys (dedicated age keys)

## Principles

- Use age, not PGP.
- Age keys are fully independent from SSH keys. Never use `ssh-to-age`.
- Every identity has its own dedicated age key: the admin, each NixOS host,
  each home.
- Every secrets file has exactly two recipients: the **admin** key and the
  **respective** key (that host or that home).
- Never commit private keys (`keys/` is gitignored except `keys/README.md`).

## Key locations and permissions

 | Identity            | Private key path                     |
 | ---                 | ---                                  |
 | Admin               | `/var/lib/sops/age/admin.txt`        |
 | NixOS host `<name>` | `/var/lib/sops/age/host-<name>.txt`  |
 | Home `<name>`       | `~/.config/sops/age/home-<name>.txt` |

Rules:

- `~/.config/sops/age` contains only that home's own key file. Every other key
  (admin, hosts) lives in `/var/lib/sops/age`.
- Because the keys are not in sops' default location, always pass the key
  explicitly (see [Editing secrets](#6-editing-secrets)).

Required permissions:

```
drwxr-xr-x root:root   /var/lib/sops
drwxr-x--- root:users  /var/lib/sops/age
.rw------- root:root   /var/lib/sops/age/*.txt
```

Set them with:

```sh
sudo install -d -m 755 -o root -g root /var/lib/sops
sudo install -d -m 750 -o root -g users /var/lib/sops/age
sudo chown root:root /var/lib/sops/age/*.txt
sudo chmod 600 /var/lib/sops/age/*.txt
```

Home key:

```sh
install -d -m 700 ~/.config/sops/age
chmod 600 ~/.config/sops/age/home-<name>.txt
```

Since the key files are `root:root 600`, reading the admin or host keys needs
`sudo`.

## 1. Create the admin key

```sh
sudo install -d -m 755 -o root -g root /var/lib/sops
sudo install -d -m 750 -o root -g users /var/lib/sops/age
sudo age-keygen -o /var/lib/sops/age/admin.txt
sudo chmod 600 /var/lib/sops/age/admin.txt
sudo age-keygen -y /var/lib/sops/age/admin.txt   # public key (age1...)
```

Save the public key for `.sops.yaml`.

## 2. Back up the admin key

Store the contents of `/var/lib/sops/age/admin.txt` in a password manager (or
an encrypted USB). If it is lost, you cannot edit any secrets file that you
don't hold the respective key for.

## 3. Create a key for each NixOS host

On the host:

```sh
sudo install -d -m 755 -o root -g root /var/lib/sops
sudo install -d -m 750 -o root -g users /var/lib/sops/age
sudo age-keygen -o /var/lib/sops/age/host-<name>.txt
sudo chmod 600 /var/lib/sops/age/host-<name>.txt
sudo age-keygen -y /var/lib/sops/age/host-<name>.txt   # public key
```

For a fresh install with `nixos-anywhere`, generate it locally and place it
with `--extra-files`:

```sh
tmp=$(mktemp -d)
install -d -m 755 "$tmp/var/lib/sops"
install -d -m 750 "$tmp/var/lib/sops/age"
age-keygen -o "$tmp/var/lib/sops/age/host-<name>.txt"
chmod 600 "$tmp/var/lib/sops/age/host-<name>.txt"
age-keygen -y "$tmp/var/lib/sops/age/host-<name>.txt"   # public key
# then: nixos-anywhere --extra-files "$tmp" ...
```

Host config (SSH keys are explicitly not used):

```nix
sops = {
  defaultSopsFile = ./secrets.yaml;
  age = {
    keyFile = "/var/lib/sops/age/host-<name>.txt";
    sshKeyPaths = [ ];
  };
  gnupg.sshKeyPaths = [ ];
  secrets.example = { };
};
```

With impermanence, persist `/var/lib/sops`.

## 4. Create a key for each home (any machine, including non-NixOS)

```sh
install -d -m 700 ~/.config/sops/age
age-keygen -o ~/.config/sops/age/home-<name>.txt
chmod 600 ~/.config/sops/age/home-<name>.txt
age-keygen -y ~/.config/sops/age/home-<name>.txt   # public key
```

Home Manager config:

```nix
sops = {
  defaultSopsFile = ./secrets.yaml;
  age.keyFile = "${config.xdg.configHome}/sops/age/home-<name>.txt";
};
```

## 5. Write `.sops.yaml`

Each rule has exactly two recipients: admin and the respective identity.

```yaml
keys:
  - &admin age1...

  - &host-laptop age1...
  - &host-ra age1...
  - &host-freya age1...

  - &home-luisgois age1...

creation_rules:
  - path_regex: hosts/laptop/secrets\.(yaml|json|env|ini)$
    key_groups: [{ age: [*admin, *host-laptop] }]
  - path_regex: hosts/ra/secrets\.(yaml|json|env|ini)$
    key_groups: [{ age: [*admin, *host-ra] }]
  - path_regex: hosts/freya/secrets\.(yaml|json|env|ini)$
    key_groups: [{ age: [*admin, *host-freya] }]
  - path_regex: homes/luisgois/secrets\.(yaml|json|env|ini)$
    key_groups: [{ age: [*admin, *home-luisgois] }]
```

One key is enough to decrypt (there is one key group, so any listed recipient
works). You never need all recipients' private keys.

## 6. Editing secrets

Sops no longer finds keys in its default location, so set the key explicitly.

With the admin key (works for every file):

```sh
SOPS_AGE_KEY_CMD='sudo cat /var/lib/sops/age/admin.txt' sops edit hosts/ra/secrets.yaml
```

With the respective key (only works for its own file):

```sh
SOPS_AGE_KEY_FILE=~/.config/sops/age/home-luisgois.txt sops edit homes/luisgois/secrets.yaml
SOPS_AGE_KEY_CMD='sudo cat /var/lib/sops/age/host-ra.txt' sops edit hosts/ra/secrets.yaml
```

The same variables apply to `sops decrypt` and `sops updatekeys`.

## 7. Add a new host or home

1. Generate its age key and note the public key:
   [host](#3-create-a-key-for-each-nixos-host) or
   [home](#4-create-a-key-for-each-home-any-machine-including-non-nixos).
2. Add it to `.sops.yaml` under `keys` and add a rule with `admin` plus it
   (see [Write `.sops.yaml`](#5-write-sopsyaml)).
3. Create or re-key the file:
   ```sh
   SOPS_AGE_KEY_CMD='sudo cat /var/lib/sops/age/admin.txt' sops updatekeys hosts/<name>/secrets.yaml
   ```
4. Put the private key on the machine, with the
   [required permissions](#key-locations-and-permissions), before the first
   activation.
5. Deploy.

## 8. Remove an identity or rotate a key

1. Delete the key from `.sops.yaml` (or replace it with the new public key).
2. Run `updatekeys` on every affected file (admin key required).
3. Rotate the secret values it could read. Old values remain in git history.

## 9. Re-key everything after any `.sops.yaml` change

```sh
SOPS_AGE_KEY_CMD='sudo cat /var/lib/sops/age/admin.txt' just sops updatekeys
```

`just sops updatekeys` runs `sops updatekeys -y` on every tracked
`secrets.yaml`. Review the `.sops.yaml` diff first, since `-y` skips the
confirmation prompt.

## 10. Resolve conflicts during merge or rebase

A conflict in `secrets.yaml` can never be solved by editing the file: the
markers would end up inside the ciphertext and the `sops` MAC would no longer
match, so `sops decrypt` refuses the result. Always resolve on the decrypted
side and re-encrypt.

### With the merge driver (recommended)

`.gitattributes` maps `secrets.yaml` to the `sops` merge driver, implemented
in `scripts/sops-merge-driver.sh`. Register it once per clone:

```sh
just sops setup-merge-driver
# = git config merge.sops.driver 'scripts/sops-merge-driver.sh %O %A %B %P'
```

Without this `git config`, git falls back to a textual merge and only puts
useless markers inside the ciphertext (abort it with `git merge --abort` and
register the driver first).

The driver:

1. decrypts the merge base, ours and theirs with the admin key;
2. three-way merges the plain YAML with `git merge-file`;
3. on a clean merge, re-encrypts the result with the recipients from
   `.sops.yaml` and git finishes on its own;
4. on a conflict, writes the plain text with conflict markers to
   `.git/sops-conflicts/<path>` — outside the working tree, so it can never
   be staged by accident — leaves our ciphertext in the working tree, and
   exits non-zero, so git reports the path as conflicted (`UU`).

To resolve:

1. Edit `.git/sops-conflicts/hosts/ra/secrets.yaml` and remove the conflict
   markers (keep one side's value, or merge the two by hand).
2. Re-encrypt it over the working tree file (encryption needs no private
   key):
   ```sh
   sops encrypt --filename-override hosts/ra/secrets.yaml \
     .git/sops-conflicts/hosts/ra/secrets.yaml > hosts/ra/secrets.yaml
   ```
3. Check that it decrypts and the MAC is intact:
   ```sh
   SOPS_AGE_KEY_CMD='sudo cat /var/lib/sops/age/admin.txt' \
     sops decrypt hosts/ra/secrets.yaml > /dev/null
   ```
4. Stage it and continue:
   ```sh
   git add hosts/ra/secrets.yaml
   git rebase --continue   # or: git merge --continue / git commit
   ```
5. Shred the plaintext:
   ```sh
   shred -u .git/sops-conflicts/hosts/ra/secrets.yaml
   ```

Notes:

- The decrypted copies in the driver's temp directory are overwritten with
  `shred` and deleted when it exits (Ctrl-C and `kill` included). This is
  best-effort: CoW filesystems, SSD wear-leveling, snapshots and backups may
  still hold the old blocks.
- The merge is a normal git line merge on decrypted YAML, so it conflicts
  exactly where a plain-text merge would, for example when both sides change
  adjacent keys. Everything else merges automatically.
- During a rebase the sides are swapped: stage 2 (`ours`) is the branch you
  rebase onto, stage 3 (`theirs`) is your own commit.
- The driver needs the admin key to decrypt. If it cannot decrypt, it aborts
  without touching the working tree: nothing is lost and nothing is merged
  by accident.
- If `.sops.yaml` changed in the same merge, resolve it first, then re-key
  ([9. Re-key everything](#9-re-key-everything-after-any-sopsyaml-change)).
- Never `git add` a decrypted `secrets.yaml`: the plaintext would land in
  git history permanently, and `gitleaks` may not notice.

### Without the driver

Resolve by hand while the path is unmerged, with the key from
[6. Editing secrets](#6-editing-secrets):

1. Extract the three stages: stage 1 is the merge base, 2 ours, 3 theirs:
   ```sh
   git show :1:hosts/ra/secrets.yaml > /tmp/base.yaml
   git show :2:hosts/ra/secrets.yaml > /tmp/ours.yaml
   git show :3:hosts/ra/secrets.yaml > /tmp/theirs.yaml
   ```
2. Decrypt them (the `.yaml` extension tells sops the format):
   ```sh
   for f in base ours theirs; do
     sops decrypt "/tmp/$f.yaml" > "/tmp/$f.plain.yaml"
   done
   ```
3. Merge the plain text:
   ```sh
   cp /tmp/ours.plain.yaml /tmp/merged.yaml
   git merge-file /tmp/merged.yaml /tmp/base.plain.yaml /tmp/theirs.plain.yaml
   ```
   A non-zero exit means conflict markers are now in `/tmp/merged.yaml`;
   remove them by hand.
4. Re-encrypt and stage:
   ```sh
   sops encrypt --filename-override hosts/ra/secrets.yaml \
     /tmp/merged.yaml > hosts/ra/secrets.yaml
   git add hosts/ra/secrets.yaml
   ```
5. Shred the plain text copies:
   ```sh
   shred -u /tmp/base.plain.yaml /tmp/ours.plain.yaml \
     /tmp/theirs.plain.yaml /tmp/merged.yaml
   rm -f /tmp/base.yaml /tmp/ours.yaml /tmp/theirs.yaml
   ```

Shortcut when one side's file is what you want: `git checkout --ours --
hosts/ra/secrets.yaml` (or `--theirs`), then re-apply the other side's
changes with `sops edit` ([6. Editing secrets](#6-editing-secrets)), using
the decrypted other stage as the reference.

## 11. Verify

- Each secrets file has a `sops:` metadata block (it is encrypted).
- `gitleaks` (pre-commit hook) passes.
- `just test` still builds the configs.
- Permissions match the table above (`ls -ld /var/lib/sops /var/lib/sops/age`
  and `ls -l /var/lib/sops/age`).

## Q&A

### Do age keys expire?

No. Age keys have no expiry date. "Expiring" a key means removing it from
`.sops.yaml` and replacing it with a new one.

### What does a compromised key mean?

Anyone holding the key and a copy of the repo can decrypt every old version of
every file that key was a recipient of, including the git history. Re-keying
does not undo that. The real fix is to change the secret values themselves
(passwords, tokens, API keys) at their providers. Re-encrypting alone does not
make an exposed secret safe.

### What is the difference between `updatekeys` and `rotate`?

- `sops updatekeys` only changes the recipients of a file. The data key stays
  the same.
- `sops rotate -i` also generates a new data key and re-encrypts the values.
  Use it after removing a recipient, so the old recipient cannot read new
  values with the old data key.

### How do I rotate a compromised host or home key?

1. Generate a new key under a new filename, keeping the old one for now:
   ```sh
   sudo age-keygen -o /var/lib/sops/age/host-<name>.new.txt
   ```
2. Replace the anchor (e.g. `&host-<name>`) in `.sops.yaml` with the new
   public key.
3. Re-key and rotate the data key, with the admin key
   ([how](#6-editing-secrets)):
   ```sh
   sops updatekeys -y hosts/<name>/secrets.yaml
   sops rotate -i hosts/<name>/secrets.yaml
   ```
4. Change the secret values the old key could read, and edit them into the
   file.
5. Install the new private key on the machine, before deploying:
   - Put it where `sops.age.keyFile` points.
   - Keep the old key in the same file until the deploy succeeds. An age key
     file can hold several keys.
   - Then delete the old key.
6. Deploy.

### How do I rotate a compromised admin key?

Same steps, but step 3 applies to every secrets file. Treat everything as
exposed and rotate all secret values.

### Why install the new key before deploying?

After step 3 the files can only be decrypted by the new key. If the machine
only has the old key, activation fails to decrypt the secrets.

### What can be automated with just?

Can be automated:

- Generating the new key and printing its public key.
- Swapping the anchor in `.sops.yaml` with `sed`.
- Running `updatekeys` and `rotate -i` on the right files.
- Copying the new key to a host over `scp`/`ssh`.

Cannot be automated:

- Changing the real secret values at their providers.
- Deciding when a key counts as compromised.
