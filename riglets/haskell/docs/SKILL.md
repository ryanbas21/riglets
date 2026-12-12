______________________________________________________________________

## name: haskell description: Build, test, format and lint Haskell projects in this rig's environment.

# Haskell

- Build and test: `cabal build`, `cabal test`
- Format: `fourmolu -i <files>`; lint: `hlint src`
- Fast feedback loop: `ghcid`
- `ghc` and `ghci` only see the libraries explicitly configured for this rig. The default package list is empty.
- Add libraries to the rig's GHC package environment in `rigup.toml`:

  ```toml
  [rigs.default.config.haskell]
  packages = ["text", "aeson", "containers"]
  ```

- This list controls packages exposed to `ghc`/`ghci`; it does not replace the project's `.cabal` dependency declarations. Declare project dependencies in the `.cabal` file as usual.

## setup

```sh
mkdir myproj && cd myproj
git init
nix flake init -t github:ryanbas21/riglets#haskell
git add -A && direnv allow # rig loads, cabal/ghc/hls now on PATH
cabal init --interactive # or --non-interactive with flags
```
