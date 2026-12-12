_:
{ pkgs, ... }:
let
  hp = pkgs.haskellPackages;
in
{

  config.riglets.haskell = {
    tools = [
      hp.ghc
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
