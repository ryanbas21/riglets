______________________________________________________________________

## name: gleam description: Build, test, format and run Gleam projects targeting the Erlang VM or JavaScript.

# Gleam

The rig provides the Gleam compiler and language server (`gleam lsp`), Erlang/OTP for BEAM-targeted projects, and Node.js for JavaScript-targeted projects. Gleam manages project dependencies through `gleam.toml` and `manifest.toml`; prefer the project's pinned dependency manifest and compiler constraints.

## Project setup

- The template creates a starter project on first shell entry by running `gleam new` in a temporary directory and copying only missing files into the project.
- Fetch dependencies with `gleam deps download`.
- Run the application: `gleam run`
- Run tests: `gleam test`
- Format: `gleam format`
- Check formatting without changing files: `gleam format --check`
- Build: `gleam build`

## Targets and runtimes

- Gleam's default target is Erlang/BEAM. Erlang/OTP is included so compiled BEAM applications can run.
- For JavaScript projects, select the JavaScript target using the project's Gleam configuration or command options supported by its pinned Gleam version. Node.js 24 is included as the runtime.
- Inspect `gleam.toml` and the project's README before changing its target; do not assume an existing project targets BEAM or JavaScript.
- JavaScript projects may also use a package manager and bundler. Those are project-level choices; install and invoke them through the project's declared dependencies rather than assuming a global tool.

## Editor integration

Use `gleam lsp` as the language-server command. The editor should launch it from the project directory so it can discover `gleam.toml` and the dependency manifest.

## Dependency hygiene

- Commit `gleam.toml` and `manifest.toml` so dependency resolution is reproducible.
- Use `gleam deps add <package>` to add dependencies rather than editing the manifest by hand.
- Prefer the compiler version required by the project's `gleam.toml`; report version mismatches rather than silently upgrading the project.
