## Automatic project initialization

Every language template now initializes missing project state when you first enter its development shell with `nix develop` (or the equivalent Rigup shell). Existing manifests and source files are left untouched, and initialization is skipped on subsequent entries.

| Template | First-entry behavior |
| --- | --- |
| Haskell | Runs non-interactive `cabal init` when no Cabal package exists. |
| TypeScript | Runs `pnpm init --yes` when `package.json` is absent. |
| OCaml | Initializes the opam root without shell-profile edits, then creates a project-local `_opam` switch using the system compiler. |
| Gleam | Generates a starter project in a temporary directory and copies only files missing from the project. |
| PureScript | Runs `spago init` when no Spago manifest exists. |
| ReScript | Creates `package.json` and `rescript.json` when missing, then installs the local ReScript compiler and runtime. |
| Elm | Runs `elm init` and accepts the standard manifest prompt when `elm.json` is absent. |

Initialization may contact package registries for first-time setup (notably opam, Spago and ReScript). It does not edit shell startup files. You can inspect each template's `scripts/riglets-init` to see exactly what its shell hook does.

After initialization, use each language's normal commands to add project dependencies and build/test your application. For example, use `cabal build`, `pnpm add`, `opam install`, `gleam deps download`, `spago install`, `pnpm add`, or `elm install` as appropriate.

For Melange, start from the OCaml template, add and pin Melange in the project's opam dependencies, and configure its Dune integration. Node.js is included in the OCaml rig for running generated JavaScript. Follow the Melange documentation for the version pinned by your project.
