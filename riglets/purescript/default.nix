_:
{ pkgs, ... }:
{
  config.riglets.purescript = {
    tools = [
      pkgs.purescript
      pkgs.haskellPackages.spago-legacy
      pkgs.nodejs_24
      pkgs.esbuild
    ];

    meta = {
      description = "PureScript compiler, Spago, Node.js and esbuild, plus conventions for PureScript development";
      intent = "cookbook";
      status = "experimental";
      version = "0.2.0";
      whenToUse = [
        "Building, testing or formatting a PureScript project"
        "Managing PureScript dependencies with Spago"
        "Compiling PureScript applications that target JavaScript"
      ];
      keywords = [ "purescript" "purs" "spago" "javascript" "node" ];
    };

    docs = ./docs;
  };
}
