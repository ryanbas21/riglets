______________________________________________________________________

## name: haskell description: Build, test, format and lint Haskell projects in this rig's environment.

# Haskell

- Build and test: `cabal build`, `cabal test`
- Format: `fourmolu -i <files>`; lint: `hlint src`
- Fast feedback loop: `ghcid`
- `ghc` and `ghci` only see the libraries configured for this rig. Other dependencies come from the `.cabal` file.

## setup

Project initialization is automatic on first shell entry: the template runs `cabal init --non-interactive --simple` only when no `.cabal` package exists. Enter with `nix develop` (or `rigup shell`). Add dependencies to the generated `.cabal` file, then run `cabal build` and `cabal test`.