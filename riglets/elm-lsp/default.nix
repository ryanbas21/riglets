self:
{ pkgs, ... }:
{
  config.riglets.elm-lsp = {
    tools = [ pkgs.elmPackages.elm-language-server ];
    meta = {
      description = "Project-local Elm language server executable";
      intent = "toolbox";
      disclosure = "none";
      status = "experimental";
      version = "0.1.0";
      whenToUse = [ ];
      keywords = [ "elm" "lsp" ];
    };
  };
}
