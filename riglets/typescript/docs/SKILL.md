---
name: typescript
description: Build, test, type-check, and maintain TypeScript and Node.js projects using pnpm in this rig's environment.
---

# TypeScript

Use this guide when working in a TypeScript or Node.js project. The companion rig provides Node.js 24, pnpm and the TypeScript compiler.

## Dependencies and project setup

- Dependencies belong to the project. Install them with `pnpm install`.
- On first shell entry, the TypeScript template runs `pnpm init --yes` only when `package.json` is absent.
- In a workspace, run recursive scripts with `pnpm -r run <script>`.

## Type-checking and scripts

- Prefer the project's pinned TypeScript version: `pnpm exec tsc --noEmit`.
- Run package scripts with `pnpm run <script>`.
- The `typescript` executable on this rig's PATH is a fallback. A project's declared devDependency should remain authoritative.

## Language server

The TypeScript toolchain riglet does not install a language server. Use a globally available `typescript-language-server`, or add the `typescript-lsp` riglet to the rig when you want the server provided by Nix.

The local `typescript-lsp` riglet provides a wrapper for Pi's `pi-lsp-tools`, which cannot send LSP initialization options. When `@effect/language-service` is installed in the workspace, that wrapper adds it to the TypeScript language server initialization. Keep this LSP riglet separate from the base TypeScript toolchain so projects can choose global or project-local server provisioning.

## Formatting and linting

Formatters and linters such as ESLint, Biome, and Prettier are project-level dependencies, not part of this rig. Follow the scripts and configuration declared by the project rather than assuming a globally supplied version.
