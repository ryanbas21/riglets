self:
{ pkgs, ... }:
{
  config.riglets.elm = {
    tools = [
      pkgs.elmPackages.elm
      pkgs.elmPackages.elm-format
    ];
    meta = {
      description = "Elm compiler and formatter, plus conventions for Elm development";
      intent = "cookbook";
      status = "experimental";
      version = "0.2.0";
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
