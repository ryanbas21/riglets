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
    nixpkgs.lib.recursiveUpdate
      (rigup { inherit inputs; projectUri = "ryanbas21/riglets"; })
      {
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
        };
      };
}
