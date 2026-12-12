_:
{ pkgs, ... }:
{
  config.riglets.typescript = {
    tools = [
      pkgs.nodejs_24
      pkgs.pnpm
      pkgs.typescript # fallback tsc; projects should pin their own
      pkgs.typescript-language-server
    ];

    meta = {
      description = "Node 24, pnpm and TypeScript tooling, plus conventions for TypeScript work";
      intent = "cookbook";
      status = "experimental";
      version = "0.1.0";
      whenToUse = [
        "Building, testing or type-checking a TypeScript/Node project"
        "Managing dependencies in a pnpm workspace"
      ];
      keywords = [ "typescript" "node" "pnpm" "monorepo" ];
    };

    docs = ./docs;
  };
}
