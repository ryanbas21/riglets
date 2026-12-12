_:
{ config, pkgs, lib, ... }:
let
  cfg = config.haskell;
  hp = pkgs.haskellPackages;
  ghc = hp.ghcWithPackages (ps: map (n: ps.${n}) cfg.packages);
in
{
  options.haskell.packages = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ "bytestring" "text" "containers" "QuickCheck" "tasty" "tasty-hunit" "tasty-quickcheck" ];
    description = "Haskell libraries available to ghc/ghci in the rig";
  };

  config.riglets.haskell = {
    tools = [
      ghc
      hp.cabal-install
      hp.haskell-language-server
      hp.fourmolu
      hp.hlint
      hp.ghcid
    ];

    meta = {
      description = "GHC, cabal, HLS, fourmolu, hlint and ghcid, plus conventions for Haskell work";
      intent = "cookbook";
      status = "experimental";
      version = "0.1.0";
      whenToUse = [
        "Building, testing, formatting or linting a Haskell project"
        "Writing or reviewing Haskell code"
      ];
      keywords = [ "haskell" "ghc" "cabal" "hls" ];
    };

    docs = ./docs;
  };
}
