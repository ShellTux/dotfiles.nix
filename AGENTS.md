# Agent guidelines for dotfiles.nix

NixOS + Home Manager dotfiles organized as a flake-parts flake. Both
`x86_64-linux` and `aarch64-linux` are supported. Treat this repository as
live system configuration: a bad change can break a machine after deployment.

## Ground rules

- Preserve pre-existing uncommitted changes. Inspect `git status` before
  editing, and never overwrite or revert user edits to unrelated files.
- Keep changes minimal and scoped. Do not reformat untouched files or do
  drive-by refactors.
- Do not browse or search `/nix/store` (`ls`, `find`, `rg`, `cat`, etc.). It is
  generated, huge, and full of stale hashes. If a specific
  store path really must be inspected, ask first.
- Do not brute-force fixes until a check turns green. On failure, read the
  error, form a hypothesis, make one targeted change, and re-run the relevant
  check. If that attempt fails or the cause is unclear, stop and report the
  error and options instead of iterating blindly.
- Do not run `nix eval`, `nix-instantiate` or similar commands to not waste tokens.
- Never deploy or mutate a running system: do not run `nixos-rebuild switch`
  or `boot`, `home-manager switch`, `nixos-anywhere`, remote
  build/target-host commands, or garbage collection unless explicitly asked.
  Local `build` and `check` commands are preferred.
- Never print, copy, decrypt, or commit secret values. Do not modify encrypted
  files by hand, and do not add plaintext credentials. If a task needs a
  secret, ask the user.
- When requirements are ambiguous, ask rather than guessing, especially for
  changes to secrets, hosts, boot/disk configuration, or flake inputs.

## Repository layout

| Path | Purpose |
| --- | --- |
| `flake.nix` | Flake inputs, systems, and flake-parts imports. |
| `flake/` | Per-system concerns: dev shell, overlays, hooks, nix-unit tests, treefmt. |
| `lib/` | Custom library functions; exported as `self.lib.flake.<name>`. |
| `modules/nixos/`, `modules/home-manager/` | Reusable option modules. |
| `hosts/<name>/` | NixOS configurations (`default.nix`, `configuration.nix`, `hardware.nix`); optional `scratch.nix` is imported automatically. |
| `homes/<name>/` | Home Manager configurations; optional `scratch.nix` is imported automatically. |
| `profiles/` | Cross-host feature bundles imported by hosts. |
| `pkgs/` | Custom packages and shell utilities. |
| `wrappers/` | `nix-wrapper-modules` wrapper definitions and flavours. |
| `examples/` | Sample nix-unit test expressions. |

The `test` host (`hosts/test`) and `test` home (`homes/test`) exist for
validation and nix-unit tests. Prefer them over real machines for experiments.

## Conventions

### Modules

- One `default.nix` per directory; register child directories in the parent's
  `imports` list. Adding a module file alone does not enable it.
- Follow the local option pattern:

  ```nix
  cfg = config.<option.path>;

  options.<option.path>.disableModule = mkOption {
    description = "Whether to disable this module configuration";
    type = bool;
    default = false;
  };

  config = mkIf (cfg.enable && !cfg.disableModule) {
    # ...
  };
  ```

- Use upstream `enable` options when available, not a second bespoke toggle.
- Use `mkDefault` for defaults so profiles, hosts, and homes can override them.
- Prefer `inherit (lib) ...` / `inherit (builtins) ...` and `pipe` in the style
  used by neighbouring files. Keep attrsets and lists in the prevailing
  alphabetical-ish order rather than introducing a new style.
- Put shell helpers next to the module that uses them and reference them with
  relative paths or `pkgs.callPackage ./script { }`.

### Hosts, homes, profiles, and library code

- Host-specific values belong in `hosts/<name>/`; user-specific values belong
  in `homes/<name>/`. Use `profiles/` for settings shared across hosts.
- Hosts and homes receive `inputs`, `inputs'`, `self`, `self'`, `system`, and
  `lib'` via `specialArgs`/`extraSpecialArgs`; use those instead of ad-hoc
  imports or hard-coded store paths.
- Register new lib helpers in `lib/flake/default.nix`; each helper lives in
  `lib/flake/<name>/default.nix`.
- Register new packages in `pkgs/default.nix` with `callPackage`, then enable
  them explicitly in a host/home config (usually via `self'.packages.<name>`).
- Shell utilities normally pair a `default.nix` using
  `pkgs.writeShellApplication` with a separate `.sh` file. Keep scripts
  shellcheck-clean (`.envrc` and `pkgs/mknix/completions/` are excluded).
- Wrappers are registered in `wrappers/default.nix` and consumed through
  `flake.wrappers.<name>` options/flavours. Do not hand-write wrapped binaries.

### Secrets

- `secrets.yaml` files are encrypted with sops-nix; `.sops.yaml` maps each
  path to its age recipients. Only edit these through `sops` when requested.
- `*.crypt.*` files are git-crypt encrypted (see `.gitattributes`); unlock the
  repo with the appropriate key before any operation involving them.
- The `keys/` directory is ignored except for `keys/README.md`. Never add
  private keys to git or embed them in Nix expressions.
- `gitleaks` runs as a pre-commit hook; any new credential-like string will be
  rejected. Use sops/git-crypt instead of superseding the hook.

## Validation

Run these before reporting work as done:

```sh
just test                # builds the NixOS and Home Manager configs for this machine/user
nix flake check --all-systems --no-build   # or: just check
git diff --check
```

For the dedicated test configurations, use
`just nixos --profile test build` and `just home --profile test build`.
Use `nix repl` with `:lf .` and the `inspect.*` options to debug evaluated
configuration. Add or update nix-unit tests in `flake/nix-unit/default.nix`
for behaviour changes; see `examples/nix-unit/test.nix` for the expression
shape.

The dev shell comes from `nix develop` / direnv and installs the linters,
sops/git-crypt tooling, and `just`.

## Hooks, formatting, and lockfile

- `.pre-commit-config.yaml` is generated by git-hooks.nix: do not edit it.
  Change hook configuration in `flake/git-hooks-nix/default.nix` instead.
- Hooks include `nixfmt`, `deadnix`, `statix`, `shellcheck`, and `gitleaks`.
  Format Nix with `nixfmt` and remove dead bindings rather than suppressing
  these checks. `statix.toml` documents the one intentional suppression.
- Do not hand-edit `flake.lock`. Update inputs only when asked with
  `nix flake update` / `just update`; lockfile commits use the flake's
  `commit-lockfile-summary` message.

## Commits

- Use conventional commit style, e.g. `feat(nixvim): neo-tree`,
  `fix(ra): caddy reverse-proxy`, `chore: update flake.lock`.
- One logical change per commit; include test/config updates in the same
  commit as the behaviour they support.
