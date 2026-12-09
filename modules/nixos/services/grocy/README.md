# Grocy

Grocy has no concept of multiple households, so this module runs **one Grocy
instance per household**. The upstream `services.grocy` module is singleton-only
(hardcoded pool `grocy`, user `grocy`, `/etc/grocy/config.php`, etc.). It stays
imported for its option definitions (`package`, `settings`, etc.), but its
singleton config is never enabled:

- `services.grocy.enable` (upstream singleton) and `services.grocy.instances`
  are mutually exclusive: define instances or enable the singleton, never both.
  The module asserts this.
- The module is active when at least one enabled
  `services.grocy.instances.<name>` exists.
- `services.grocy.disableModule = true` turns the whole module off.
- Per-instance users, PHP-FPM pools, config files, and Caddy vhosts are owned by
  this module.

## Adding an instance

The attribute name is the instance name and drives every default. The smallest
usable instance is:

```nix
services.grocy.instances.quinta.site.exposure = [ "public" ];
```

Recommended, to match an existing Portuguese household:

```nix
services.grocy.instances.quinta = {
  site.exposure = [ "public" ];
  settings = {
    culture = "pt_PT";
    currency = "EUR";
    calendar.firstDayOfWeek = 0;
  };
};
```

That creates, automatically:

| Resource | Value |
| --- | --- |
| System user/group | `grocy-quinta` |
| Data directory | `/var/lib/grocy-quinta` |
| PHP-FPM pool | `grocy-quinta` (`phpfpm-grocy-quinta.service`) |
| Config file | `/etc/grocy-quinta/config.php` |
| Setup service | `grocy-quinta-setup.service` (clears `viewcache` on boot) |
| Caddy vhost | `https://grocy-quinta.<fqdn>` when `public` is exposed |
| Local Caddy vhost | `https://grocy-quinta.<localFqdn>` when `local` is exposed |
| Homepage template | `grocy-quinta` (not displayed until referenced) |
| MOTD entry | `Grocy (quinta)` |

New instances start with an empty database on first boot. No manual `mkdir`,
`chown`, user creation, or Caddy/PHP-FPM/systemd edits are needed.

## What can be omitted

Only `site.exposure` is required for a reachable instance. Everything else has
a default derived from the instance name:

| Option | Default |
| --- | --- |
| `enable` | `true` |
| `user` / `group` | `grocy-<name>` |
| `dataDir` | `/var/lib/grocy-<name>` |
| `package` | `services.grocy.package` (`pkgs.grocy`) |
| `site.subdomain` | `grocy-<name>` |
| `site.exposure` | `[ ]` — **no vhost is generated** |
| `site.reverse-proxy` | `caddy` (only Caddy is supported) |
| `site.description` | auto-generated |
| `settings.culture` | `"en"` |
| `settings.currency` | `"USD"` |
| `settings.calendar.showWeekNumber` | `true` |
| `settings.calendar.firstDayOfWeek` | `null` |
| `settings.entryPage` | `"stock"` |
| `extraConfig` | `""` |
| `homepage.enable` | `true` |
| `homepage.templateName` | `grocy-<name>` |
| `homepage.display` | `Grocy (<name>)` |
| `homepage.apiKeyVariable` | `HOMEPAGE_VAR_GROCY_<NAME>_KEY` |

`site.exposure` accepts `"public"`, `"local"`, or both. With the default empty
list the instance runs but is not reachable through Caddy.

Use lowercase letters, digits, and dashes for the instance name. It becomes part
of Unix usernames, systemd unit names, and filesystem paths.

## Dashboard and API key

The instance is added to Homepage only if its template is referenced in the
group list in `hosts/ra/config/services/homepage-dashboard/default.crypt.nix`:

```nix
"🏠 Casa" = mkGroup [
  "mealie"
  "grocy"
  "grocy-quinta" # new instance
];
```

The generated template also contains the stock/chore widget definition, marked
with `widget.enable = mkDefault false`. If you only want the dashboard link,
leave it disabled. If you want the widget, override it and put the key in the
sops `homepage-dashboard/environment` secret:

```nix
services.homepage-dashboard.service-templates."grocy-quinta".widget.enable = true;
# sops: HOMEPAGE_VAR_GROCY_QUINTA_KEY=<key from the Grocy UI>
```

Each instance has its own API key, generated in its own Grocy UI (Manage API
keys). Do not reuse the key from another instance.

## Migrating an existing singleton

If you move an existing upstream singleton into `instances`, set `user`,
`group`, `dataDir`, and `site.subdomain` explicitly so its data and URL survive.
For example, a legacy instance under `/var/lib/grocy` with URL `grocy.<fqdn>`
would look like this:

| Option | Value |
| --- | --- |
| `user` / `group` | `grocy` |
| `dataDir` | `/var/lib/grocy` |
| `site.subdomain` | `grocy` (not the `grocy-casa` default) |
| `homepage.templateName` | `grocy` |
| `homepage.display` | `Grocy` |
| `homepage.apiKeyVariable` | `HOMEPAGE_VAR_GROCY_KEY` |

The explicit `site.subdomain` is what keeps the old `grocy.<fqdn>` URL instead
of the `grocy-${name}` default. New instances do not need these overrides.

The ra host config lives in `hosts/ra/server.crypt.nix` and the dashboard group
list in `hosts/ra/config/services/homepage-dashboard/default.crypt.nix`. Both
are git-crypt encrypted, so unlock the repository before editing them.

## Backups and data

Each instance is self-contained in its `dataDir`:

- `grocy.db` — SQLite database
- `storage/` — uploaded files
- `plugins/`, `viewcache/`, `settingoverrides/`

Back up a running instance with SQLite's online backup or by stopping its
`phpfpm-grocy-<name>.service` first:

```sh
sqlite3 /var/lib/grocy-quinta/grocy.db ".backup '/var/lib/grocy-quinta/grocy.db.bak'"
```

Renaming an instance attribute changes its default `dataDir`, user, and pool,
pointing it at an empty directory. Pick the name once and keep it, or set
`user`, `group`, and `dataDir` explicitly.

## Validation

Build and evaluate without deploying:

```sh
nixfmt modules/nixos/services/grocy/default.nix
deadnix --fail modules/nixos/services/grocy/default.nix
statix check modules/nixos/services/grocy/default.nix
just test
just nixos --profile ra build
nix flake check --all-systems --no-build
```

Deploy only when intended:

```sh
just nixos --profile ra switch
```

## Troubleshooting

- **Instance has no URL** — `site.exposure` is still `[ ]`. Set `public` and/or
  `local`.
- **Instance missing from Homepage** — add its `homepage.templateName` to a
  `mkGroup` list. Adding it while the instance is disabled traces an “unknown
  service template” warning, because disabled instances generate no template.
- **Homepage widget missing/401** — enable `widget.enable` on the generated
  template and set `HOMEPAGE_VAR_GROCY_<NAME>_KEY` in the sops environment file.
- **Changes to `viewcache` do not persist** — expected; `grocy-<name>-setup`
  clears it on every boot, matching upstream behaviour.
- **`site.reverse-proxy = "nginx"` fails** — intentional; this module now
  generates Caddy vhosts only. The assertion rejects non-Caddy instances.
- **`services.grocy.enable = true` fails evaluation when instances are defined**
  — also intentional; the upstream singleton and `services.grocy.instances` are
  mutually exclusive. Remove one of them.
