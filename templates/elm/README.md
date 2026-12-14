# Elm project template

This template provides the Nix development environment and rigup configuration for Elm. It includes a small `src/Main.elm` example, but intentionally does not check in generated Elm project metadata.

Initialize the project manifest using the compiler:

```sh
elm init
```

This creates `elm.json` and the `src/` source directory. Then compile the example:

```sh
elm make src/Main.elm
```

Format source files with `elm-format --yes src`. The rig also provides `elm-language-server` for editor integration.
