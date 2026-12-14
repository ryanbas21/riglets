______________________________________________________________________

## name: ocaml description: Work on OCaml and Melange projects with opam, dune and Node.js, using a per-project local switch.

# OCaml and Melange

The OCaml compiler, Dune, `ocaml-lsp-server`, `ocamlformat` and Melange come from the project's opam switch (`_opam/`), not from this rig. The rig provides opam, system build tools and Node.js for running and tooling the generated JavaScript.

## First-time setup in an OCaml project

- On first shell entry, the template initializes the opam root with `opam init --bare --yes` if needed, then creates a project-local switch using the Nix-provided system compiler and installs Dune, `ocaml-lsp-server` and `ocamlformat` once.
- The shell hook activates the local switch automatically; no shell startup files are modified.
- Add project dependencies and development tools to the project's opam files, then install them with `opam install . --deps-only --with-test` or the appropriate project command.

## Melange projects

Melange is an OCaml-to-JavaScript compiler and belongs in the OCaml project's opam/Dune dependency graph; do not install a second global compiler from Nix. Follow the Melange version and Dune integration documented by the project, and pin them in its opam files.

Typical workflow:

- Add Melange to the project's opam dependencies and configure its Dune rules as described by the Melange documentation for the version in use.
- Build generated JavaScript with `dune build`.
- Run JavaScript tests or the generated application with the project's Node-based scripts (for example, `npm test` or `pnpm test` when those scripts are defined).
- Keep JavaScript package dependencies and bundler configuration in the project; this rig supplies Node.js, not a global application toolchain.

Do not assume every Melange project uses the same Dune stanza or JavaScript bundler. Inspect `dune`, `package.json` and the lockfile before changing build commands.

## Everyday OCaml commands

- Build: `dune build`; test: `dune test`; format: `dune fmt`; REPL: `utop`
- If `.ocamlformat` pins a `version=`, install exactly that version of `ocamlformat` in the switch.
- If a package fails on a missing system library (gmp, libffi, openssl), say so. Do not try to fix it with `opam depext`, which doesn't work on NixOS.
