# Riglets, skills and the RIG.md manifest

This repository follows Rigup's composition model. A riglet is the reusable unit; a rig is a composition of riglets selected for a project or workflow.

## Riglets are capabilities, not a separate skill subsystem

A riglet may contain any combination of:

- **Knowledge**: a root `SKILL.md`, supporting references, examples, or scripts.
- **Tools**: executables made available by Nix and exposed to the rig.
- **Configuration**: files and settings that make those tools usable.

Keep related knowledge and tools together when they describe one cohesive capability. A tooling-oriented riglet is still useful without a `SKILL.md`; a skill-oriented riglet may be documentation-only or may bundle the tools its instructions depend on. Do not create a separate skill registry, skill-management layer, or category of special Nix modules.

### Naming skill-focused riglets

Use the normal riglet namespace and composition mechanism. For a riglet whose primary purpose is one standalone skill, use a `<topic>-skill` name. For a curated set of related skills, use `<topic>-skills`.

This is a naming convention, not a different type of riglet. The Nix module still defines `config.riglets.<name>`, and projects still select it under the source flake key in `rigup.toml`.

Existing public riglet names such as `haskell`, `typescript`, and `obsidian` remain unchanged for compatibility. They already bundle cohesive knowledge and/or tools; there is no need to rename or split them merely to apply the convention. Use the suffix for new skill-focused riglets and for future extractions when there is a concrete, reusable capability to publish.

Do not add placeholder skills or speculative packages. Add only skills whose subject, instructions, and intended use are known and maintainable.

## Compose rigs with rigup.toml

Rigs are compositions. Select local riglets and riglets from any flake input by using the input's name as the key:

```toml
[rigs.default.riglets]
self = ["typescript", "shell"]
rigup = ["code-search", "lsp-servers"]
```

A Haskell project can select its Haskell capability without selecting a particular agent harness:

```toml
[rigs.default.riglets]
self = ["haskell", "shell"]
rigup = ["code-search", "lsp-servers"]
```

A project that wants the known Obsidian skill collection can add it explicitly:

```toml
[rigs.default.riglets]
self = ["typescript", "obsidian"]
```

The keys (`self`, `rigup`, and any other flake input name) identify where the selected riglets come from. The values are riglet names exported by that flake. There is no central skill registry: Nix flakes are the distribution and dependency mechanism.

Keep project compositions intentional. Put language-specific knowledge alongside its language toolchain (for example, Haskell design guidance in `haskell`). Put cross-language workflows in their own opt-in riglets (for example, a Ralph Loop playbook). Avoid umbrella skill bundles: select only the capabilities relevant to the active project or task. Language tooling should not implicitly pull in a harness, personal preferences, or unrelated skills. Use imports inside a riglet only when it has a genuine dependency on another riglet; otherwise, compose them at the rig level.

## Write discoverable skill documentation

Rigup discovers riglets through Nix metadata, not by parsing the YAML frontmatter in `SKILL.md`. For each riglet, the generated manifest uses metadata from `meta`:

- `description`: a concise statement of what the riglet provides.
- `whenToUse`: concrete situations that should trigger consulting the riglet.
- `keywords`: useful search and matching terms.
- `intent`: what kind of knowledge the document contains (`sourcebook`, `toolbox`, `cookbook`, or `playbook`). Rigup also supports `base` for implementation-only riglets; `base` must use `disclosure = "none"` and is not shown in the manifest.
- `mainDocFile`: the document the agent should read first; it defaults to `SKILL.md`.

For example:

```nix
meta = {
  description = "Guidance for building Effect applications with services, layers and typed errors";
  intent = "cookbook";
  whenToUse = [
    "Writing Effect services or layers"
    "Modeling and handling errors in Effect programs"
  ];
  keywords = [ "typescript" "effect" "services" "layers" ];
  # disclosure defaults to "lazy" in Rigup.
};
```

The description and `whenToUse` entries are the primary discovery cues. Make them concrete and task-oriented; avoid generic phrases such as "helps with development". An empty `whenToUse` list means Rigup treats the riglet as something the agent should consult immediately at startup, so skill-focused riglets should normally provide explicit use cases.

A skill-oriented riglet should expose its main document through `docs`, normally as a root `SKILL.md`. Follow the Agent Skills frontmatter convention in that file too, so the document remains portable and understandable in other skill-compatible environments:

```yaml
---
name: effect-skill
description: Build Effect applications using services, layers, schemas, and typed error handling.
---
```

That frontmatter is useful to Agent Skills consumers, but it does not replace Rigup's Nix `meta` fields and is not what Rigup uses to generate `RIG.md`.

Keep the main `SKILL.md` focused. Put detailed workflows, reference material, and larger examples in adjacent files, then link to them from the main document. Rigup instructs the agent to read supporting files only when the main document points to them.

## How the agent discovers and uses skills

Only riglets selected into the active rig are available to the agent. During a build, Rigup generates `RIG.md` from the selected riglets' metadata and documentation paths.

With the default `disclosure = "lazy"`, each riglet's manifest entry includes its name, version, intent, a short explanation of what it contains, description, keywords, applicable `whenToUse` use cases, and the source path to its `mainDocFile`. The contents of the main document are not embedded in the manifest.

The agent-facing workflow written into `RIG.md` is:

1. Read the manifest and match the task against the riglets' `whenToUse` entries.
2. Read the linked `mainDocFile` for each matching riglet. This is the riglet's primary operational knowledge; do not treat a riglet as an executable tool.
3. Follow references and relative links explicitly mentioned by that main document, only when their details are needed. Do not search the docs directory speculatively.
4. Use the tools described by the document. In a built home, the tools are under `.local/bin` after sourcing `activate.sh`; in `rigup shell`, the tools are already on `PATH`.

If `whenToUse` is empty, Rigup's schema defines that as a request to consult the riglet immediately at startup. Avoid empty use-case lists for optional skills, or they will not behave like opt-in, task-matched knowledge.

## RIG.md is a generated manifest, not a skill file

`RIG.md` is generated by Rigup when a rig is built. It is not a source file to author or maintain by hand, and it should not be copied into individual riglets.

A built home contains:

- `RIG.md`: the agent-facing manifest and workflow instructions.
- `docs/<riglet-name>/`: each selected riglet's documentation tree.
- `.local/bin/`: the combined tool executables.
- `.config/`: merged configuration for wrapped tools.
- `activate.sh`: adds the rig's tool directory to `PATH`.

In `rigup shell`, Rigup exposes `$RIG_MANIFEST` (the generated manifest) and `$RIG_DOCS` (the documentation root), and puts the rig's tools on `PATH`.

The manifest's disclosure setting controls how much of each main document is shown:

- `lazy` (the default): show metadata and the document path; the agent reads the document when its use cases match.
- `shallow-toc`: include a table of contents for the main document (heading levels 1–2).
- `deep-toc`: include the full table of contents.
- `eager`: inline the full main document in the manifest.
- `none`: omit the riglet from the manifest.

Most optional skills should use the default lazy disclosure. Rigup's schema already defaults to `lazy`; avoid hard-coding it in a riglet module, so consumers can override the disclosure policy when composing their rig.

## Inspect the manifest and composition

Build and inspect a rig with:

```sh
rigup build .
cat result/RIG.md
rigup show --detailed .
rigup inspect
```

Inside `rigup shell`, inspect the generated manifest and docs roots with:

```sh
cat "$RIG_MANIFEST"
ls "$RIG_DOCS"
```

When a riglet changes, update its own module and documentation; Rigup will regenerate the manifest from the composed rig. Do not hand-edit generated `RIG.md` output.
