# Scratch files

`hosts/<name>/scratch.nix` and `homes/<name>/scratch.nix` are optional,
per-profile local override files.

- They are imported automatically by `hosts/default.nix` and
  `homes/default.nix` when present.
- Evaluation still works when a file is missing (`builtins.pathExists`).
- A placeholder `scratch.nix` is kept in the git repository for every host and
  home profile so the file always exists.

## Local-only changes

Git cannot ignore changes to a file that is already tracked. To keep local
experiments out of `git status` and accidental commits, mark the file as
skip-worktree in your clone:

```sh
git update-index --skip-worktree hosts/<name>/scratch.nix
git update-index --skip-worktree homes/<name>/scratch.nix
```

To start tracking changes again:

```sh
git update-index --no-skip-worktree hosts/<name>/scratch.nix
git update-index --no-skip-worktree homes/<name>/scratch.nix
```

Notes:

- `skip-worktree` is local to your clone; it is not stored in the repository.
- `scratch.nix` files are NixOS/Home Manager modules. Keep them as valid Nix
  modules, for example:

  ```nix
  { ... }:
  {
  }
  ```
- Because this repository is a Git flake, Nix reads tracked files from Git.
  If you use `skip-worktree`, confirm your build command sees your working-tree
  edits (for example by using a `path:` flake reference) before relying on a
  scratch change.
