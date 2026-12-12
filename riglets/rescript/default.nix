_:
{ pkgs, ... }:
{
  config.riglets.rescript = {
    tools = [
      pkgs.nodejs_24
      pkgs.pnpm
    ];

    meta = {
      description = "Node.js and pnpm for ReScript projects, plus conventions for ReScript development";
      intent = "cookbook";
      status = "experimental";
      version = "0.1.0";
      whenToUse = [
        "Building, formatting or type-checking a ReScript project"
        "Developing ReScript applications that compile to JavaScript"
        "Managing ReScript and JavaScript dependencies with pnpm"
      ];
      keywords = [ "rescript" "javascript" "node" "pnpm" "compiler" ];
    };

    docs = ./docs;
  };
}
