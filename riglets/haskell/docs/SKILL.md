---
name: haskell
description: Build, test, format, lint, and review Haskell projects using this rig's GHC and Cabal toolchain.
---

# Haskell

Use this guide when working in a Haskell project. The companion rig provides GHC, Cabal, Fourmolu, HLint and ghcid.

## Dependencies, build and test

- Declare project dependencies in the package's `.cabal` file.
- Let Cabal resolve and manage the project's package dependencies; do not add project libraries to the Nix rig configuration.
- Build the project with `cabal build`.
- Run the test suite with `cabal test`.
- Use `cabal repl` for an interactive GHCi session with the package's declared dependencies.
- Use `ghcid` for a fast edit/compile feedback loop.

The rig supplies the compiler and development tools. Cabal owns the project package graph, keeping project dependencies alongside the project and allowing Cabal to construct the appropriate package environment.

## Formatting and linting

- Format Haskell source with `fourmolu -i <files>`.
- Lint source with `hlint src`.
- Follow the formatting and lint configuration already present in the project.

## Language server

The Haskell toolchain riglet does not install HLS. Use a globally available `haskell-language-server-wrapper`, or add the `haskell-lsp` riglet when you want HLS supplied by the project's Nix environment.

## Code design and refactoring

Read [code-design.md](code-design.md) when writing, reviewing, or refactoring Haskell modules; introducing domain types or internal seams; reducing duplication; or extracting algebraic/pure logic. It contains the Haskell-specific design heuristics and refactoring checklist.

## Project initialization

The Haskell template initializes a project on first shell entry only when no Cabal package exists. It runs:

```sh
cabal init --non-interactive --simple
```

Enter the environment with `nix develop` or `rigup shell`. After initialization, add dependencies to the generated `.cabal` file, then use the normal Cabal build and test commands.
