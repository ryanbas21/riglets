# riglets

A personal, opinionated toolkit for starting projects with Nix and bringing along the tools and agent workflows I like.

The goal is to keep **agent setup independent from Nix project configuration**. Agent harnesses, preferences, skills, and supporting utilities should be reusable and opt-in rather than baked into every language environment. At the same time, project templates should make it quick to get a reproducible Nix development environment with sensible language tooling and a few useful defaults.

This repository uses [Rigup](https://github.com/YPares/rigup.nix) to compose those pieces. Its riglets can provide Nix packages, configuration, and agent-facing knowledge; project templates provide a starting point for a new codebase. You can use the Nix development environment without adopting my agent setup, or compose in only the agent capabilities you want.

## Upstream riglets and ownership

The [`YPares/rigup.nix` riglet collection](https://github.com/YPares/rigup.nix/tree/main/riglets) is the upstream project's collection and remains the canonical home for those riglets. It includes agent-harness integrations, shared agent tooling and MCP integrations, plus knowledge about Rigup and creating riglets.

This repository **does not mirror or take ownership of that collection**. It consumes upstream riglets directly where they fit, and focuses on project environments, language toolchains, templates, and additional personal workflows. A project can select riglets from both sources in one `rigup.toml`; use the upstream implementation rather than duplicating it here. Where this repository needs a deliberate local adaptation, it should remain a small, clearly documented wrapper around the upstream module.

**Maturity:** this is a new, personal project. Expect rough edges and breaking changes. It is provided as-is, without guarantees; review the Nix expressions and initialization scripts before using them, and use it at your own risk. Contributions and feedback are welcome, but compatibility and long-term support are not promised.

A **riglet** is a composable capability: it can bundle documentation (often a `SKILL.md`), executable tools, and the configuration those tools need. Documentation is optional for tooling-only riglets; a skill-focused riglet can also be documentation-only. A **rig** combines riglets into a project environment: a development shell with the required tools on `PATH`, plus a generated `RIG.md` manifest that tells the agent what is available and when to use it.

![Riglets architecture: projects select independent riglets, Rigup composes them into a rig, and the result provides tools, configuration and an agent-facing manifest.](assets/architecture.svg)

For the composition model, skill naming convention, and how agents should use `RIG.md`, see **[Riglets, skills and the RIG.md manifest](docs/riglets-and-skills.md)**.

## Quick start

### 1. Install rigup (once per machine)

You need Nix with flakes enabled.

```sh
nix profile add github:YPares/rigup.nix#rigup
```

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
- `elm`

The template provides the Nix flake and rigup configuration. The first development-shell entry initializes missing language project metadata automatically.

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
my-riglets = ["haskell", "pi", "git-setup"]
rigup = ["code-search", "lsp-servers"]
```

To opt into the personal Pi setup and Obsidian skills as well:

```toml
[rigs.default.riglets]
my-riglets = ["haskell", "pi", "pi-personal", "herdr", "obsidian", "git-setup"]
rigup = ["code-search", "lsp-servers"]
```

You can instead select another harness, omit an agent harness entirely, or add only a reusable capability/skill riglet. A riglet does not need to be a skill-only package: tooling and the instructions that explain how to use it can live together. When a riglet is primarily a standalone skill, name it `<topic>-skill`; use `<topic>-skills` for a curated collection. Existing names remain stable for compatibility. `pi-personal` is explicitly personal configuration; it is never a dependency of a language riglet. It contains preferences and extensions, not a catch-all skill library. Skills live with the language or workflow they describe and are selected independently. `herdr` is a separate terminal-workspace capability and can be composed with Pi, another harness, or no agent harness at all. The `ryan-agents` rig exported by this repository is a convenience composition for this maintainer's own setup, not a default for projects.

To launch the configured Pi entrypoint, run `rigup run .#default`. Leave `pi` out when you want only the development shell.

Workflow-specific knowledge stays opt-in. For example, compose `pi` with `ralph-loop-skill` when a task needs the Ralph Loop playbook; ordinary language rigs do not include it.

### Shell tools

The project templates also include the composable `shell` riglet by default. It provides `zoxide` (the `z` command), `bat`, and `fzf`; each tool can be disabled independently in `rigup.toml`. You can keep all three, opt out of just one, or disable the whole set.

See the **[Shell riglet README](riglets/shell/README.md)** for the complete opt-in/opt-out guide and shell integration details.

## Override the personal model router

The `pi-personal` riglet reads its routing policy from the `model-router` flake input. This repository provides a default at `config/model-router/model-router.json`, so no override is required. A consuming flake can provide its own directory and make Riglets follow it:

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

## Use a rig directly from GitHub

You can inspect or enter one of this repository's exported rigs without creating a project or cloning the repository:

```sh
rigup show --detailed github:ryanbas21/riglets
rigup inspect "github:ryanbas21/riglets#typescript"
rigup shell "github:ryanbas21/riglets#typescript"
rigup build "github:ryanbas21/riglets#typescript"
```

This **uses an existing rig**; it does not scaffold a project. To create a new project, use the template workflow above.

## Automatic project initialization

Every language template initializes missing project state when you first enter its development shell with `nix develop` (or the equivalent Rigup shell). Existing manifests and source files are left untouched, and initialization is skipped on subsequent entries.

| Template | First-entry behavior |
| --- | --- |
| Haskell | Runs non-interactive `cabal init` when no Cabal package exists. |
| TypeScript | Runs `pnpm init --yes` when `package.json` is absent. |
| OCaml | Initializes the opam root without shell-profile edits, then creates a project-local `_opam` switch using the Nix-provided system compiler. |
| Gleam | Generates a starter project in a temporary directory and copies only files missing from the project. |
| PureScript | Runs `spago init` when no Spago manifest exists. |
| ReScript | Creates `package.json` and `rescript.json` when missing, then installs the local ReScript compiler and runtime. |
| Elm | Runs `elm init` and accepts the standard manifest prompt when `elm.json` is absent. |

First-time setup may contact package registries (notably opam, Spago and ReScript). It does not edit shell startup files. Inspect each template's `scripts/riglets-init` to see exactly what its shell hook does.

After initialization, add project dependencies and build/test with the language's normal commands: `cabal build`, `pnpm add`, `opam install`, `gleam deps download`, `spago install`, or `elm make`. Elm dependencies can be added to `elm.json` with `elm install <author/package>`.

For Melange, start from the OCaml template, add and pin Melange in the project's opam dependencies, and configure its Dune integration. Node.js is included in the OCaml rig for running generated JavaScript. Follow the Melange documentation for the version pinned by your project.

## Choose global or project-local language servers

Language toolchain riglets do not install language servers by default. This keeps the project environment useful whether an editor or agent uses globally installed servers or packages its own servers.

To use globally installed servers, select only the language toolchain riglet (for example, `typescript`, `haskell`, or `elm`). Make sure the server executable is available on the environment's `PATH`.

To pin a server in the Rigup environment, add its separate LSP riglet to the same composition:

```toml
[rigs.default.riglets]
my-riglets = ["typescript", "typescript-lsp", "shell"]
```

The available pairs are:

| Language toolchain | Optional local LSP riglet |
| --- | --- |
| `typescript` | `typescript-lsp` |
| `haskell` | `haskell-lsp` |
| `elm` | `elm-lsp` |

The TypeScript LSP riglet provides the Effect-aware wrapper needed by the configured Pi LSP tools. It is intentionally separate from the TypeScript compiler/toolchain riglet. When you prefer a global TypeScript server, omit `typescript-lsp`; Pi's LSP extension can resolve the server from the environment's `PATH` (or use its own configured installation behavior).

This split is opt-in and does not change the language templates' default compositions. A project can choose local servers independently of the editor it uses; Neovim configuration remains outside this repository.

## Available riglets

| Riglet in this repository | Tools / purpose |
| --- | --- |
| `pi` | Rigup's Pi entrypoint and Bun runtime |
| `pi-personal` | Personal Pi settings, extensions, overridable model-router config, supporting tools and personal skills |
| `herdr` | Herdr terminal workspace manager and its independent personal configuration, keybindings and plugin actions (Linux package) |
| `shell` | Composable interactive shell tools: zoxide, bat and fzf (each independently configurable) |
| `git-fzf` | fzf-powered Git object pickers and Fish/Bash/Zsh shell bindings |
| `git-setup` (local wrapper) | Imports upstream Git tooling and safety defaults, while preserving host Git identity/config |
| `obsidian` | Official [Obsidian skills](https://github.com/obsidianmd/obsidian-skills): Markdown, Bases, Canvas, CLI, Headless, Defuddle and Knap |
| `haskell` | GHC, Cabal, Fourmolu, HLint and ghcid; Cabal manages project dependencies; includes Haskell code-design guidance |
| `haskell-lsp` | Optional project-local Haskell Language Server |
| `typescript` | Node.js 24, pnpm and TypeScript compiler |
| `typescript-lsp` | Optional project-local TypeScript language server with the Effect initialization shim used by Pi's LSP tools |
| `ocaml` | opam and system build tools; compiler, Dune and editor tools are managed by the project's opam switch |
| `gleam` | Gleam compiler and language server, Erlang/OTP and Node.js 24 |
| `purescript` | PureScript compiler, Spago, Node.js 24 and esbuild |
| `rescript` | Node.js 24 and pnpm; projects pin their ReScript compiler and editor tooling |
| `elm` | Elm compiler and elm-format |
| `elm-lsp` | Optional project-local Elm language server |
| `ralph-loop-skill` | Optional Pi Ralph Loop instructions and RALPH.md task templates |

The table above lists capabilities maintained in this repository. The local `git-setup` entry is intentionally only an adapter: it imports the upstream `git-setup` module and changes the identity configuration so the host user's Git identity is preserved.

Other examples consume upstream riglets directly from the `rigup` flake:

| Upstream-owned riglet | How this repository uses it |
| --- | --- |
| `git-setup` | Imported by the local wrapper described above; upstream owns the underlying tooling and safety defaults |
| `code-search` | Selected directly for agent-facing code search tools and workflows |
| `lsp-servers` | Selected directly for language-server tooling |

Explore the [full upstream riglet collection](https://github.com/YPares/rigup.nix/tree/main/riglets) for its other harnesses, integrations, and Rigup knowledge.

## Update the pinned riglet source

After a new version of this repository is published, update the consuming project's flake input:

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

See [Riglets, skills and the RIG.md manifest](docs/riglets-and-skills.md) for the composition and documentation conventions, including Nix metadata, optional `SKILL.md` documentation, disclosure, and naming.

1. Create `riglets/<name>/default.nix`. Add `docs/` with a root `SKILL.md` when the riglet provides agent-facing knowledge. A riglet with no docs must set `meta.disclosure = "none"`; otherwise Rigup expects its `mainDocFile` to exist.
2. Define `config.riglets.<name>` in the module; the name must match the directory.
3. Add a test rig to the root `rigup.toml`:

   ```toml
   [rigs.<name>.riglets]
   self = ["<name>"]
   ```

4. Add a project template under `templates/<name>/` if the riglet should have a starter project.
5. Register the template under `templates` in the root `flake.nix`.
6. Run `git add -A && nix flake check`.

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
      intent = "toolbox"; # sourcebook | toolbox | cookbook | playbook
      # Use intent = "base" only for an implementation riglet with disclosure = "none".
      status = "experimental";
      version = "0.1.0";
      whenToUse = [ "..." ];
      keywords = [ "..." ];
    };
    # docs = ./docs; # optional; include when this riglet has agent-facing documentation.
  };
}
```

To reuse another riglet, import it through the flake inputs, for example `imports = [ self.inputs.rigup.riglets.code-search ]`.

