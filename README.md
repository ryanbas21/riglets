# riglets

A collection of [rigup](https://github.com/YPares/rigup.nix) riglets and project templates.

A **riglet** packages an agent skill (`SKILL.md`) with the tools it needs. A **rig** combines riglets into a project environment: a development shell with the required tools on `PATH`, plus a `RIG.md` manifest for the agent.

## Quick start

### 1. Install rigup (once per machine)

You need Nix with flakes enabled.

```sh
nix profile add github:YPares/rigup.nix#rigup
```

| Riglet | Provides |
| ------------ | ------------------------------------------------------------------------ |
| `pi` | Pi harness and Bun runtime |
| `pi-personal` | Personal Pi settings, model-router defaults, and personal agent utilities |
| `obsidian` | Shared Obsidian vault workflow skill |
| `haskell` | ghc (with configurable libs), cabal, HLS, fourmolu, hlint, ghcid |
| `typescript` | node 24, pnpm, tsc, typescript-language-server |
| `ocaml` | opam + system build tools. Compiler, dune, LSP come from an opam switch. |
| `gleam` | Gleam compiler and LSP, Erlang/OTP, Node.js 24 |
| `purescript` | PureScript compiler and tooling. |
| `rescript` | Node.js 24 and pnpm; projects pin their own ReScript compiler and editor tooling. |

On older Nix versions, use `nix profile install` instead of `nix profile add`.

When prompted, allow the `rigup.cachix.org` and `cache.numtide.com` binary caches. They avoid rebuilding dependencies locally.

### 2. Create a project from a template

You do **not** need to clone this repository. Create a new project directly from one of its templates:

```sh
nix flake new -t github:ryanbas21/riglets#typescript my-app
cd my-app
git add -A
```

Replace `typescript` with one of the available templates:

- `haskell`
- `typescript`
- `ocaml`
- `gleam`
- `purescript`
- `rescript`

The template provides the Nix flake and rigup configuration. Initialize the language project and its dependencies using that language's own tooling (examples below).

If the template includes an `.envrc` and you use direnv, run:

```sh
direnv allow
```

### 3. Enter the development environment

From the new project directory:

```sh
rigup shell
```

This opens the default rig's development shell. The shell provides the rig's tools and sets `$RIG_MANIFEST` to the generated `RIG.md` manifest.

Useful commands:

```sh
rigup show --detailed .  # list available riglets and rigs
rigup inspect            # inspect the default rig and its configuration
rigup build              # build the rig's home directory of symlinks
```

To leave the shell, type `exit`.

**Platform note:** the rigup Pi entrypoint is available on Linux only because the current `llm-agents.nix` package is Linux-only. The riglets flake still exports the language environments on Darwin; those rigs provide their tools and docs but do not expose a Pi launch entrypoint there.

## Choose your agent composition

Language templates are deliberately agent-neutral: a Haskell project starts with Haskell tooling, and a TypeScript project starts with TypeScript tooling. Neither selects Pi, personal settings, or Obsidian on your behalf.

Add only the capabilities you want to the project's `rigup.toml`. For example, to use the shared Pi harness with Haskell:

```toml
[rigs.default.riglets]
my-riglets = ["haskell", "pi"]
rigup = ["git-setup", "code-search", "lsp-servers"]
```

To opt into the personal Pi setup and Obsidian skills as well:

```toml
[rigs.default.riglets]
my-riglets = ["haskell", "pi", "pi-personal", "obsidian"]
rigup = ["git-setup", "code-search", "lsp-servers"]
```

You can instead select another harness, omit an agent harness entirely, or add only a reusable skill. `pi-personal` is explicitly personal configuration; it is never a dependency of a language riglet. The `ryan-agents` rig exported by this repository is a convenience composition for this maintainer's own setup, not a default for projects.

### Override the personal model router

The `pi-personal` riglet uses the `model-router` flake input. Riglets ships a working default at `config/model-router/model-router.json`, so no override is required. A consuming flake can provide its own directory and make Riglets follow it:

```nix
inputs = {
  model-router = {
    url = "path:./config/model-router";
    flake = false;
  };
  riglets = {
    url = "github:ryanbas21/riglets";
    inputs.model-router.follows = "model-router";
  };
};
```

The supplied directory must contain `model-router.json`. This keeps model selection and routing policy outside the Riglets repository while preserving an out-of-the-box default.

## Launch the project agent

From a project that declares its rig in `rigup.toml`, launch Pi through that rig's entrypoint. For example, if your project defines language-named rigs:

```bash
rigup run .#haskell
rigup run .#typescript
```

The Haskell and TypeScript templates in this repository name their project rig `default`, so launch those with `rigup run .#default`. Use `rigup shell .#default` when you want only the composed tool environment in a subshell rather than launching the agent.

## Use a rig directly from GitHub

You can inspect or enter one of this repository's exported rigs without creating a project or cloning the repository:

```sh
rigup show --detailed github:ryanbas21/riglets
rigup inspect "github:ryanbas21/riglets#typescript"
rigup shell "github:ryanbas21/riglets#typescript"
rigup build "github:ryanbas21/riglets#typescript"
```

This **uses an existing rig**; it does not scaffold a project. To create a new project, use the template workflow above.

## Initialize the language project

After creating the project from its template, initialize the language-specific project in that directory. The template supplies the environment; the language's package manager owns project dependencies.

- **Haskell:** run `cabal init --interactive`. Add project dependencies to the `.cabal` file or `cabal.project`.
- **TypeScript:** run `pnpm init`, then add dependencies with `pnpm add` (and development dependencies with `pnpm add -D`).
- **OCaml:** initialize opam once with `opam init`, then create a local switch with `opam switch create . --deps-only --with-test`. Install project tools as needed, for example `opam install ocaml-lsp-server ocamlformat utop odoc`. The template's `.gitignore` excludes `_opam/` and `_build/`.
- **Gleam:** run `gleam new my_app` in a suitable subdirectory (or initialize the current directory using the Gleam CLI's supported workflow), then run `gleam deps download`. Use `gleam run`, `gleam test`, and `gleam format`. The rig includes Erlang/OTP for BEAM targets and Node.js for JavaScript targets.
- **PureScript:** use Spago to initialize the project and manage dependencies; see the [Spago documentation](https://github.com/purescript/spago).
- **ReScript:** add the compiler to the project with `pnpm add -D rescript`, then follow the initializer and configuration instructions for that installed version. Build with `pnpm exec rescript build`.

For Melange, start from the OCaml template, add and pin Melange in the project's opam dependencies, and configure its Dune integration. Node.js is included in the OCaml rig for running generated JavaScript. Follow the Melange documentation for the version pinned by your project.

## Available riglets

# | Riglet | Tools / purpose | | --- | --- |

| `pi` | Rigup's Pi entrypoint and Bun runtime |
| `pi-personal` | Personal Pi settings, extensions, model-router input, Herdr config, utilities and personal skills |
| `obsidian` | Official [Obsidian skills](https://github.com/obsidianmd/obsidian-skills): Markdown, Bases, Canvas, CLI, Headless, Defuddle and Knap |

> > > > > > > | `haskell` | GHC, Cabal, Haskell Language Server, Fourmolu, HLint and ghcid; optional GHC package set |
> > > > > > > | `typescript` | Node.js 24, pnpm, TypeScript compiler and TypeScript language server |
> > > > > > > | `ocaml` | opam and system build tools; compiler, Dune and editor tools are managed by the project's opam switch |
> > > > > > > | `gleam` | Gleam compiler and language server, Erlang/OTP and Node.js 24 |
> > > > > > > | `purescript` | PureScript compiler, Spago, Node.js 24 and esbuild |
> > > > > > > | `rescript` | Node.js 24 and pnpm; projects pin their ReScript compiler and editor tooling |

## Customize a project's rig

A project's `rigup.toml` selects the riglets that make up each rig. For example:

```toml
[rigs.default.riglets]
my-riglets = ["haskell"]       # this repository, using the flake input name "my-riglets"
rigup = ["code-search"]        # riglets exported by rigup.nix

[rigs.default.config.haskell]
# Example Haskell riglet option: libraries available to ghc/ghci
packages = ["bytestring", "text", "containers", "megaparsec"]
```

The key under `[rigs.default.riglets]` must match a flake input name in your project's `flake.nix`. Use `self` for riglets defined in the project itself.

To update the pinned riglet repository after changes are published:

```sh
nix flake update my-riglets
# If the update is not visible:
nix flake update my-riglets --refresh
```

If you use direnv, reload the environment after updating:

```sh
direnv reload
```

## Working on this repository

To develop or test the riglets in this checkout:

```sh
git add -A                    # Nix flakes only include files known to Git
rigup show --detailed .
rigup shell .#typescript
rigup inspect .#typescript
rigup build .#typescript
```

Without the rigup CLI, enter the generated Nix development shell directly (replace the system if needed):

```sh
nix develop .#rigs.x86_64-linux.typescript.shell
cat "$RIG_MANIFEST"
nix flake check
```

## Add a riglet

1. Create `riglets/<name>/default.nix` and `riglets/<name>/docs/SKILL.md`.
1. Define `config.riglets.<name>` in the module; the name must match the directory.
1. Add a test rig to the root `rigup.toml`:

```toml
[rigs.<name>.riglets]
self = ["<name>"]
```

1. Add a project template under `templates/<name>/` if the riglet should have a starter project.

1. Register the template under `templates` in the root `flake.nix`.

1. Run `git add -A && nix flake check`.

1. Add a project template under `templates/<name>/` if the riglet should have a starter project.

1. Register the template under `templates` in the root `flake.nix`.

1. Run `git add -A && nix flake check`.

A minimal riglet module looks like:

```nix
self:
{ pkgs, ... }:
{
  # imports = [ self.riglets.other ];
  config.riglets.<name> = {
    tools = [ pkgs.something ];
    meta = {
      description = "...";
      intent = "cookbook"; # base | sourcebook | toolbox | cookbook | playbook
      status = "experimental";
      version = "0.1.0";
      whenToUse = [ "..." ];
      keywords = [ "..." ];
    };
    docs = ./docs;
  };
}
```

To reuse another riglet, import it through the flake inputs, for example `imports = [ self.inputs.rigup.riglets.code-search ]`.

## Gotchas

- `git add -A` after creating any file. Untracked files are invisible to flakes.
- Each rig exposes its riglet documentation under `docRoot`, one directory per riglet. Consumers can map those directories into their agent harness's skill discovery path. The `agents` rig composes the reusable Pi runtime, personal Pi preferences, and shared Obsidian skill. Language rigs compose the reusable runtime, personal Pi setup, shared skills, and their language-specific tools/docs. Projects select a language rig to receive the complete personal developer-agent environment; the host deployment materializes the personal Pi config and supplies secrets.
- `checkRiglets = true` and `checkRigs = true` in the root `flake.nix` enable flake checks that build individual riglets and composed rigs.
- `pi` is the reusable harness; `pi-personal` is an opt-in personal configuration; `obsidian` exposes the official Obsidian skill collection as an opt-in riglet. The `ryan-agents` convenience rig composes all three for the maintainer only.
- Language riglets never import agent or personal riglets. Each project chooses its composition explicitly in `rigup.toml`.
- Each rig exposes its riglet documentation under `docRoot`, one directory per riglet. Harness integrations can map those directories into their skill discovery path.
