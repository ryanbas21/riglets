---
name: elm
description: Build, test, format and develop Elm applications with the Elm compiler and formatter.
---

# Elm

The rig provides the Elm compiler and elm-format. Elm applications use `elm.json` to declare their Elm version, source directories and package dependencies. Keep the compiler and package versions compatible with the project's manifest.

## Project workflow

- On first shell entry, the template runs `elm init` and accepts its standard confirmation when `elm.json` is absent. It does not replace an existing manifest.
- Download and verify dependencies with `elm make src/Main.elm`.
- Build an optimized application with `elm make src/Main.elm --optimize`.
- Run the Elm test suite with the project's test tooling; add `elm-explorations/test` when tests are needed.
- Format source files with `elm-format --yes src`; use `elm-format --validate src` in checks.

## Editor support

The Elm toolchain riglet does not install a language server. Use a globally available `elm-language-server`, or add the `elm-lsp` riglet when you want the server supplied by the project's Nix environment. Launch it from the project root so it can discover `elm.json` and the package cache.

## Elm architecture and conventions

- Prefer the Elm Architecture: model application state, define messages, and implement `init`, `update` and `view` explicitly.
- Keep commands and subscriptions at the edges of the application; keep update logic deterministic where practical.
- Use custom types to model domain states rather than loosely related booleans or stringly typed values.
- Inspect the project's Elm version and dependencies before adopting APIs from newer package releases.

## Dependency hygiene

- Commit `elm.json` and `elm-tooling.json` if the project uses Elm tooling configuration.
- Use `elm install <author/package>` to add packages and let Elm update `elm.json`.
- Do not edit generated package-cache contents by hand.
