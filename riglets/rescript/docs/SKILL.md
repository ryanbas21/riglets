______________________________________________________________________

## name: rescript description: Develop ReScript applications with the project's pinned ReScript compiler and Node.js tooling.

# ReScript

ReScript is a typed language that compiles to JavaScript. This rig provides Node.js 24 and pnpm; keep the ReScript compiler and project-specific JavaScript dependencies pinned in the project rather than relying on a global compiler.

## Project workflow

- On first shell entry, the template creates `package.json` and `rescript.json` if absent, then installs the project-local ReScript compiler and runtime.
- Follow the configuration format documented for the installed ReScript version. ReScript CLI conventions can vary between major versions.
- Install dependencies with `pnpm install`.
- Build with the project's local compiler: `pnpm exec rescript build`.
- For continuous development, use `pnpm exec rescript build -w` where supported by the pinned compiler version.
- Run JavaScript entry points and project scripts with Node.js or `pnpm run <script>`.
- Use the formatter supplied by the installed ReScript toolchain; check the pinned version's CLI help for supported format/check commands.

## Editor support

Install the ReScript editor extension appropriate to your editor and compiler version. Do not assume an independent system-wide language server is available from this rig.

## Conventions

- Commit the package manifest and lockfile so compiler and JavaScript dependency versions are reproducible.
- Prefer `pnpm exec` to ensure commands use the project's local compiler.
- Keep generated build output out of version control (the template ignores `lib/`, `node_modules/` and `dist/`).
- Consult the documentation matching the project's pinned ReScript major version before changing compiler configuration.
