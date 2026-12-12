______________________________________________________________________

## name: haskell description: Build, test, format and lint Haskell projects in this rig's environment.

# Haskell

- Build and test: `cabal build`, `cabal test`
- Format: `fourmolu -i <files>`; lint: `hlint src`
- Fast feedback loop: `ghcid`
- `ghc` and `ghci` only see the libraries configured for this rig. Other dependencies come from the `.cabal` file.

## setup

mkdir myproj && cd myproj
git init
nix flake init -t github:ryanbas21/riglets#haskell
git add -A && direnv allow # rig loads, cabal/ghc/hls now on PATH
cabal init --interactive # or --non-interactive with flags
