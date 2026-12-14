self:
{ pkgs, ... }:
{
  config.riglets.elm = {
    tools = [
      pkgs.elmPackages.elm
      pkgs.elmPackages.elm-format
      pkgs.elmPackages.elm-language-server
    ];
    meta = {
      description = "Elm compiler, formatter and language server, plus conventions for Elm development";
      intent = "cookbook";
      status = "experimental";
      version = "0.1.0";
      whenToUse = [
        "Building, testing or formatting an Elm application"
        "Developing browser applications with The Elm Architecture"
        "Working with Elm packages and elm.json"
      ];
      keywords = [ "elm" "functional" "frontend" "browser" "the-elm-architecture" ];
    };
    docs = ./docs;
  };
}
