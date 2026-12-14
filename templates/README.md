# Project templates

The language templates create a starter project that consumes this repository's
riglets. After initializing a project, edit `flake.nix` and replace the
`projectUri = "your-org/your-project"` placeholder with a stable identifier
for your own project (for example, `acme/payments-api`). This identifier is
used by rigup to identify the consuming project in diagnostics.

The templates are available through `rigup new` or directly with
`nix flake init --template github:ryanbas21/riglets#typescript` (replace
`typescript` with `haskell`, `ocaml`, `gleam`, `purescript`, or
`rescript` as appropriate).
