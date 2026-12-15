# Project templates

This directory contains starter projects for the seven language riglets that
are published as flake templates:

- `elm`
- `gleam`
- `haskell`
- `ocaml`
- `purescript`
- `rescript`
- `typescript`

Create a new project in a new directory with:

```sh
nix flake new -t github:ryanbas21/riglets#typescript my-app
cd my-app
git add -A
```

Replace `typescript` with any of the template names above. To initialize an
existing, empty directory instead, run
`nix flake init -t github:ryanbas21/riglets#typescript` from that directory.

Each template starts with the matching language riglet and a `rigup.toml`.
On first development-shell entry, the template initializes missing language
project metadata and local toolchain state without replacing existing project
files. Some first-time setup steps contact package registries; see the
repository README for per-language behavior.

After creating the project, replace the
`projectUri = "your-org/your-project"` placeholder in `flake.nix` with a
stable identifier for your project (for example, `acme/payments-api`). This
identifier is used by rigup to identify the consuming project in diagnostics.

## Riglets that are not project templates

Not every riglet needs a starter project. The repository also provides
reusable capabilities such as `pi` (the Pi agent harness), `pi-personal`
(personal Pi configuration), `herdr` (terminal workspace manager and personal
configuration), `obsidian` (Obsidian skills), `git-fzf`
(fzf-powered Git pickers), and `git-setup` (host Git configuration
integration). Add these to a project's `rigup.toml` when needed; they are
intentionally not separate language templates.
