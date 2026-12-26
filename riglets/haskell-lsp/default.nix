self:
{ pkgs, ... }:
{
  config.riglets.haskell-lsp = {
    tools = [ pkgs.haskellPackages.haskell-language-server ];
    meta = {
      description = "Project-local Haskell Language Server executable";
      intent = "toolbox";
      disclosure = "none";
      status = "experimental";
      version = "0.1.0";
      whenToUse = [ ];
      keywords = [ "haskell" "hls" "lsp" ];
    };
  };
}
