# luisgois

## Activate home-manager profile

> [!TIP]
> `--profile` can be omitted, it defaults to the current user name.

```sh
just home switch --profile=luisgois
# List generations
just home generations --profile=luisgois
```

## Secrets keys

Age keys are dedicated (never derived from SSH). Each secrets file has two
recipients: `admin` and this home. See
[sops key management](../../docs/sops-key-management.md) for the full workflow.

1. Key file location (set in `homes/default.nix`)

```sh
~/.config/sops/age/home-luisgois.txt

# Or check nix option
just home repl --profile=luisgois
nix-repl> config.sops.age.keyFile
"/home/luisgois/.config/sops/age/home-luisgois.txt"
```

Only this home's key may live in `~/.config/sops/age`. The admin and host keys
live in `/var/lib/sops/age`.

2. Create the output directory

```sh
$ install -d -m 700 ~/.config/sops/age
```

3. Generate the sops key file

```sh
$ age-keygen -o ~/.config/sops/age/home-luisgois.txt
$ chmod 600 ~/.config/sops/age/home-luisgois.txt
```

4. Get public key

```sh
$ age-keygen -y ~/.config/sops/age/home-luisgois.txt
```

5. Update `.sops.yaml`

```diff
 keys:
   - &admin agepublickey_admin
+
+  - &home-luisgois agepublickey_luisgois
 creation_rules:
+  - path_regex: homes/luisgois/secrets\.(yaml|json|env|ini)$
+    key_groups: [{ age: [*admin, *home-luisgois] }]
```

6. Create `secrets.yaml` with the admin key

```sh
$ SOPS_AGE_KEY_CMD='sudo cat /var/lib/sops/age/admin.txt' sops homes/luisgois/secrets.yaml
```

7. Edit `secrets.yaml`

```sh
# With the admin key
$ SOPS_AGE_KEY_CMD='sudo cat /var/lib/sops/age/admin.txt' sops edit homes/luisgois/secrets.yaml
# With the home key
$ SOPS_AGE_KEY_FILE=~/.config/sops/age/home-luisgois.txt sops edit homes/luisgois/secrets.yaml
```

8. Update Nix configuration to provide your `secrets.yaml`

```nix
sops.defaultSopsFile = ./secrets.yaml;
```
