# riglets

Personal monorepo of [rigup](https://github.com/YPares/rigup.nix) riglets and project templates.

A **riglet** is a skill (`SKILL.md`) packaged with the tools it needs. A **rig** is a set of riglets. In a project, a rig gives you a dev shell with the tools on `PATH` and a `RIG.md` manifest the agent can read.

## Layout

```
flake.nix  flake.lock  rigup.toml     # rigup.toml = one test rig per riglet
riglets/<name>/default.nix            # the riglet module
riglets/<name>/docs/SKILL.md          # the skill text
templates/<name>/                     # project template per ecosystem
```

| Riglet | Provides |
| ------------ | ------------------------------------------------------------------------ |
| `haskell` | ghc (with configurable libs), cabal, HLS, fourmolu, hlint, ghcid |
| `typescript` | node 24, pnpm, tsc, typescript-language-server |
| `ocaml` | opam + system build tools. Compiler, dune, LSP come from an opam switch. |
| `gleam` | Gleam compiler and LSP, Erlang/OTP, Node.js 24 |
| `ocaml` | opam + system build tools + Node.js. OCaml compiler, dune, LSP, ocamlformat and Melange come from the project's opam switch. |
| `rescript` | Node.js 24 and pnpm; projects pin their own ReScript compiler and editor tooling. |

## Setup (once per machine)

```
nix profile add github:YPares/rigup.nix#rigup    # older Nix: "install" instead of "add"
```

Accept the `rigup.cachix.org` / `cache.numtide.com` caches when prompted.

## Try a riglet from this repo

```
git add -A                                  # flakes only see tracked files
rigup show --detailed .                     # list riglets and rigs
rigup shell ".#typescript"                  # sub-shell with the rig's tools + $RIG_MANIFEST
rigup inspect ".#typescript"                # options, defaults, current values
rigup build ".#typescript"                  # build the rig as a folder of symlinks
```

Without the CLI:

```
nix develop .#rigs.x86_64-linux.typescript.shell
cat $RIG_MANIFEST
nix flake check
```

## Start a project from a template

```
mkdir myproj && cd myproj
git init
nix flake init -t github:ryanbas21/riglets#typescript    # or #haskell, #ocaml, #rescript
nix flake init -t github:ryanbas21/riglets#typescript    # or #haskell, #ocaml, #gleam
git add -A
direnv allow
```

Then edit `projectUri` in the new `flake.nix` (it's only a label in error messages).

Create the rig first, then run the language's own init inside it:

- **Haskell:** `cabal init --interactive`
- **TypeScript:** `pnpm init`, then `pnpm install`
- **OCaml:** `opam init` (once per machine), then `opam switch create . --deps-only --with-test`, then `opam install ocaml-lsp-server ocamlformat utop odoc`. Add `_opam/` and `_build/` to `.gitignore` (the template does).
- **Gleam:** `gleam new my_app`, then `cd my_app && gleam deps download`. Use `gleam run`, `gleam test`, and `gleam format`; the rig includes Erlang/OTP for BEAM projects and Node.js for JavaScript projects.
- **Melange:** start from the OCaml template (`#ocaml`); add and pin Melange in the project's opam dependencies and configure its Dune integration. Node.js is included in the OCaml rig for running the generated JavaScript. Follow the Melange docs matching the version pinned by the project.
- **ReScript:** add the compiler as a project dev dependency with `pnpm add -D rescript`, then follow the initializer and configuration instructions for that pinned ReScript version. Build with `pnpm exec rescript build`.

## Customize a project's rig

Everything lives in the project's `rigup.toml`:

```toml
[rigs.default.riglets]
my-riglets = ["haskell"]          # riglets from this repo (flake input name = my-riglets)
rigup = ["code-search"]           # riglets from rigup itself

[rigs.default.config.haskell]     # haskell riglet option: libs visible to ghc/ghci
packages = ["bytestring", "text", "containers", "megaparsec"]
```

The key on the left must match a flake input name (`self` means the project's own `riglets/`).

## Update

- Improved a riglet here? Open a PR
- In a project: `nix flake update my-riglets`, then `direnv reload`.
- Push not showing up: `nix flake update my-riglets --refresh`.

## Add a riglet

1. Create `riglets/<name>/default.nix` and `riglets/<name>/docs/SKILL.md`.
1. The module must define `config.riglets.<name>`, and `<name>` must match the directory name.
1. Add a test rig to the root `rigup.toml`:
   ```toml
   [rigs.<name>.riglets]
   self = ["<name>"]
   ```
1. Copy a template: `cp -r templates/typescript templates/<name>`, then change the riglet name in its `rigup.toml`.
1. Register it under `templates` in `flake.nix`.
1. `git add -A && nix flake check`.

Skeleton:

```nix
self:
{ pkgs, ... }: {
  # imports = [ self.riglets.other ];   # always self.riglets.*, never a relative path
  config.riglets.<name> = {
    tools = [ pkgs.something ];
    meta = {
      description = "...";
      intent = "cookbook";   # base | sourcebook | toolbox | cookbook | playbook
      status = "experimental";
      version = "0.1.0";
      whenToUse = [ "..." ];
      keywords = [ "..." ];
    };
    docs = ./docs;
  };
}
```

To share tools across riglets, import another riglet, e.g. `imports = [ self.inputs.rigup.riglets.code-search ];`

## Gotchas

- `git add -A` after creating any file. Untracked files are invisible to flakes.
- `checkRigs = true` / `checkRiglets = true` in `flake.nix` makes `nix flake check` build every rig and riglet. It's currently off.
- Skills in rigs are project-scoped. Global skills for pi are managed in the NixOS config, not here.
