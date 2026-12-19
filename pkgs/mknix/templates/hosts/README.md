# HOST_NAME

![GOD_NAME](GOD_IMAGE_URL)

## Install nixos on a remote machine

```sh
nixos-anywhere --flake .#HOST_NAME --vm-test
nixos-anywhere --flake .#HOST_NAME --target-host root@<ip address>
ssh-keygen -R <ip address>
```

## Build nixos machine

> [!NOTE]
> For building in a remote machine you might need to force request a tty, with
> `NIX_SSHOPTS='-o RequestTTY=force'`.

> [!IMPORTANT]
> For the remote ssh user, if not root, make sure to add it to the
> `nix.settings.trusted-users` list.

> [!TIP]
> `--profile` can be omitted, it defaults to the current hostname.

```sh
# Local machine
just nixos switch --profile=HOST_NAME
# Build locally, activate remotely
just nixos switch --profile=HOST_NAME --target='<user>@<ip address>'
# Build and activate remotely
just nixos switch --profile=HOST_NAME --build-host='<user>@<ip address>' --target='<user>@<ip address>'
```

## Secrets keys

Age keys are dedicated (never derived from SSH). Each secrets file has two
recipients: `admin` and this host. See
[sops key management](../../docs/sops-key-management.md) for the full workflow.

1. Key file location (set in `hosts/default.nix`)

```sh
/var/lib/sops/age/host-HOST_NAME.txt

# Or check nix option
just nixos repl --profile=HOST_NAME
nix-repl> config.sops.age.keyFile
"/var/lib/sops/age/host-HOST_NAME.txt"
```

2. Create the directories with the required permissions

```sh
$ sudo install -d -m 755 -o root -g root /var/lib/sops
$ sudo install -d -m 750 -o root -g users /var/lib/sops/age
```

3. Generate the sops key file

```sh
$ sudo age-keygen -o /var/lib/sops/age/host-HOST_NAME.txt
$ sudo chmod 600 /var/lib/sops/age/host-HOST_NAME.txt
```

For a fresh install, generate it locally under a temporary root and pass it
with `nixos-anywhere --extra-files <dir>`.

4. Get public key

```sh
$ sudo age-keygen -y /var/lib/sops/age/host-HOST_NAME.txt
```

5. Update `.sops.yaml`

```diff
 keys:
   - &admin agepublickey_admin
+
+  - &host-HOST_NAME agepublickey_HOST_NAME
 creation_rules:
+  - path_regex: hosts/HOST_NAME/secrets\.(yaml|json|env|ini)$
+    key_groups: [{ age: [*admin, *host-HOST_NAME] }]
```

6. Create `secrets.yaml` with the admin key

```sh
$ SOPS_AGE_KEY_CMD='sudo cat /var/lib/sops/age/admin.txt' sops hosts/HOST_NAME/secrets.yaml
```

7. Edit `secrets.yaml`

```sh
# With the admin key
$ SOPS_AGE_KEY_CMD='sudo cat /var/lib/sops/age/admin.txt' sops edit hosts/HOST_NAME/secrets.yaml
# With the host key
$ SOPS_AGE_KEY_CMD='sudo cat /var/lib/sops/age/host-HOST_NAME.txt' sops edit hosts/HOST_NAME/secrets.yaml
```

8. Update Nix configuration to provide your `secrets.yaml`

```nix
sops.defaultSopsFile = ./secrets.yaml;
```
