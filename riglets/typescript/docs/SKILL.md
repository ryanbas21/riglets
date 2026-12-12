______________________________________________________________________

## name: typescript description: Build, test and type-check TypeScript projects with Node 24 and pnpm in this rig's environment.

# TypeScript

- Install: `pnpm install` (use `--frozen-lockfile` in CI-like runs)
- Type-check with the project's own TypeScript: `pnpm exec tsc --noEmit`
- Run scripts via `pnpm run <script>`; in a workspace, `pnpm -r run <script>`
- The `typescript` on PATH is only a fallback. Projects pin their own version as a devDependency, so prefer `pnpm exec`.
- Linters and formatters (eslint, biome, prettier) are per-project devDependencies, not part of this rig.
