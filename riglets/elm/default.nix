_: { pkgs, ... }: {
  config.riglets.elm =
    {
      tools = [
        pkgs.elmPackages.elm
        pkgs.elmPackages.elm-language-server
        pkgs.elmPackages.elm-watch
        pkgs.elmPackages.elm-format
        pkgs.elmPackages.elm-review
        pkgs.elmPackages.elm-test
        pkgs.nodejs_24
      ];

      meta = {
        description = "A developer shell for working on elm.";
        intent = "cookbook";
        status = "experimental";
        version = "0.1.0";
        whenToUse = [
          "Building, testing, formatting or running an Elm project"
          "Developing Elm applications..."
          "Compiling Elm projects to javascript"
        ];
        keywords = [ "Elm" "elm-lang" "fp" "browser" ];

      };
      docs = ./docs;

    };
}
