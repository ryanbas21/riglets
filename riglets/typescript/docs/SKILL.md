---
name: typescript
description: Build, test, type-check, and maintain TypeScript and Node.js projects using pnpm in this rig's environment.
---

# TypeScript

Use this guide when working in a TypeScript or Node.js project. The companion rig provides Node.js 24, pnpm, the TypeScript compiler, and the TypeScript language server.

## Dependencies and project setup

- Dependencies belong to the project. Install them with `pnpm install`.
- On first shell entry, the TypeScript template runs `pnpm init --yes` only when `package.json` is absent.
- In a workspace, run recursive scripts with `pnpm -r run <script>`.

## Type-checking and scripts

- Prefer the project's pinned TypeScript version: `pnpm exec tsc --noEmit`.
- Run package scripts with `pnpm run <script>`.
- The `typescript` executable on this rig's PATH is a fallback. A project's declared devDependency should remain authoritative.

## Language server

Use `typescript-language-server` from the project root. If the project has `@effect/language-service` installed, the rig's wrapper adds that plugin to the TypeScript language server initialization. This is conditional on the package being present in the current workspace.

## Formatting and linting

Formatters and linters such as ESLint, Biome, and Prettier are project-level dependencies, not part of this rig. Follow the scripts and configuration declared by the project rather than assuming a globally supplied version.
