______________________________________________________________________

## name: ocaml description: Work on OCaml projects with opam and dune, using a per-project local switch.

# OCaml

The compiler, dune, `ocaml-lsp-server` and `ocamlformat` come from the project's opam switch (`_opam/`), not from this rig. The rig provides opam plus the system tools it needs to build packages.

## First-time setup in a project

- One-time per machine: `opam init`
- Create the local switch from the project's opam file: `opam switch create . --deps-only --with-test`
- Add dev tools: `opam install ocaml-lsp-server ocamlformat utop odoc`
- Load the switch into the shell: `eval $(opam env)`

## Everyday commands

- Build: `dune build`; test: `dune test`; format: `dune fmt`; REPL: `utop`
- If `.ocamlformat` pins a `version=`, install exactly that version of `ocamlformat` in the switch.
- If a package fails on a missing system library (gmp, libffi, openssl), say so. Do not try to fix it with `opam depext`, which doesn't work on NixOS.
