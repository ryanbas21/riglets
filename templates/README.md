# Project templates

The language templates create a starter project that consumes this repository's
riglets. After initializing a project, edit `flake.nix` and replace the
`projectUri = "your-org/your-project"` placeholder with a stable identifier
for your own project (for example, `acme/payments-api`). This identifier is
used by rigup to identify the consuming project in diagnostics.

The templates are available through `rigup new` or directly with
`nix flake init --template github:ryanbas21/riglets#typescript` (replace
`typescript` with `haskell`, `ocaml`, `gleam`, `purescript`, or
`rescript`, or `elm` as appropriate).


Each template runs its `scripts/riglets-init` hook on first development-shell entry. It creates missing language metadata and local toolchain state without replacing existing project files. Some first-time setup steps contact package registries; see the repository README for the per-language behavior.
