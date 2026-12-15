{
  description = "Opinionated Nix project templates and composable agent/tooling riglets";
  nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" "https://rigup.cachix.org" ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "rigup.cachix.org-1:0+eycVc+C66sup2VdP2dmJWYYYzY7HakY9Kcjsuuals="
    ];
  };
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    rigup = {
      url = "github:YPares/rigup.nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.llm-agents.follows = "llm-agents";
    };
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    obsidian-skills = {
      url = "github:obsidianmd/obsidian-skills";
      flake = false;
    };
    personal-dotfiles = {
      url = "github:ryanbas21/dotfiles";
      flake = false;
    };
    # Separate routing policy so consumers can replace it without overriding
    # the rest of the personal Pi configuration.
    model-router = {
      url = "path:./config/model-router";
      flake = false;
    };
  };
  outputs = { nixpkgs, rigup, ... }@inputs:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f (import nixpkgs { inherit system; }));
      rigupOutputs = rigup {
        inherit inputs;
        projectUri = "ryanbas21/riglets";
        checkRiglets = true;
        checkRigs = true;
      };
    in
    nixpkgs.lib.recursiveUpdate rigupOutputs {
      templates = {
        haskell = { path = ./templates/haskell; description = "Haskell project with a rigup rig"; };
        typescript = { path = ./templates/typescript; description = "TypeScript project with a rigup rig"; };
        ocaml = { path = ./templates/ocaml; description = "OCaml project with a rigup rig"; };
        gleam = { path = ./templates/gleam; description = "Gleam project with a rigup rig"; };
        purescript = { path = ./templates/purescript; description = "purescript project with a rigup rig"; };
        rescript = { path = ./templates/rescript; description = "ReScript project with a rigup rig"; };
        elm = { path = ./templates/elm; description = "Elm application with a rigup rig"; };
      };
      # direnv loads this shell from the repository root. Keep it backed by
      # a real rig so $RIG_MANIFEST and the rig's tools are available there.
      devShells = forAllSystems (pkgs: {
        default = rigupOutputs.rigs.${pkgs.system}.ryan-agents.shell;
      });
    };
}
