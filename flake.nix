{
  description = "Monorepo of rigup riglets";

  nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" "https://rigup.cachix.org" ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "rigup.cachix.org-1:0+eycVc+C66sup2VdP2dmJWYYYzY7HakY9Kcjsuuals="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    rigup.url = "github:YPares/rigup.nix";

  };
  outputs = { nixpkgs, rigup, ... }@inputs:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f (import nixpkgs { inherit system; }));
      # Build every riglet's docs, tools, config and manifest as flake checks.
      rigupOutputs = rigup {
        inherit inputs;
        projectUri = "ryanbas21/riglets";
        checkRiglets = true;
      };
    in
    nixpkgs.lib.recursiveUpdate rigupOutputs {
      templates = {
        haskell = {
          path = ./templates/haskell;
          description = "Haskell project with a rigup rig";
        };
        typescript = {
          path = ./templates/typescript;
          description = "TypeScript project with a rigup rig";
        };
        ocaml = {
          path = ./templates/ocaml;
          description = "OCaml project with a rigup rig";
        };
        gleam = {
          path = ./templates/gleam;
          description = "Gleam project with a rigup rig";
        };
        purescript = {
          path = ./templates/purescript;
          description = "purescript project with a rigup rig";
        };
        rescript = {
          path = ./templates/rescript;
          description = "ReScript project with a rigup rig";
        };
        elm = {
          path = ./templates/elm;
          description = "Elm project with a rigup rig";
        };
      };

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            # Add the toolchains you use across the riglets/templates, e.g.:
            # ghc cabal-install nodejs ocaml purescript
          ];
        };
      });
    };
}
