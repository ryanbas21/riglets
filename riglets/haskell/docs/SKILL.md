---
name: haskell
description: Build, test, format, lint, and review Haskell projects using this rig's GHC and Cabal toolchain.
---

# Haskell

Use this guide when working in a Haskell project. The companion rig provides GHC, Cabal, HLS, Fourmolu, HLint, and ghcid.

## Build and test

- Build the project with `cabal build`.
- Run the test suite with `cabal test`.
- Use `ghcid` for a fast edit/compile feedback loop.
- Add project dependencies to the package's `.cabal` file and resolve them with Cabal.

## Formatting and linting

- Format Haskell source with `fourmolu -i <files>`.
- Lint source with `hlint src`.
- Follow the formatting and lint configuration already present in the project.

## GHC package environment

The `ghc` and `ghci` executables in this rig are built with the libraries configured through the rig's `haskell.packages` option. This is a convenience set for interactive work, not a replacement for declaring dependencies in the project's `.cabal` file. Keep the package manifest authoritative.

## Project initialization

The Haskell template initializes a project on first shell entry only when no Cabal package exists. It runs:

```sh
cabal init --non-interactive --simple
```

Enter the environment with `nix develop` or `rigup shell`. After initialization, add dependencies to the generated `.cabal` file, then use the normal Cabal build and test commands.
