______________________________________________________________________

## name: purescript description: Work on PureScript projects with the compiler, Spago and JavaScript tooling.

# PureScript

The rig provides the PureScript compiler (purs), the legacy Spago CLI, Node.js 24 and esbuild. Keep the project's compiler and package-set versions aligned with its existing configuration. Editor language servers and formatters should be installed at project scope when the project requires them.

## First-time setup in a project

- The template runs `spago init` on first shell entry when no Spago manifest exists.
- Download dependencies with `spago install`.
- Build with `spago build`.
- Run tests with `spago test`.

## JavaScript tooling

- Node.js is available for running generated JavaScript and project scripts.
- esbuild is available for bundling when the project uses it.
- Treat bundlers, formatters and editor integrations as project-level choices; inspect `spago.yaml`, package manifests and existing scripts before adding or changing tools.

## Dependency hygiene

- Commit the project's Spago configuration and lock/manifest files when present.
- Prefer Spago commands for dependency changes rather than editing generated dependency state by hand.
- Avoid upgrading the PureScript compiler or Spago independently of the project's compatibility constraints.
