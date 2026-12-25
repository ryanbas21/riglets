---
name: ralph-loop-skill
description: Operate Pi's Ralph Loop autonomous coding workflow and author safe RALPH.md task definitions. Use when starting, drafting, resuming, inspecting, or stopping a loop, or when handling long-running iterative coding work.
---

# Ralph Loop

This skill documents the Pi `pi-ralph-loop` extension. It is separate from personal Pi preferences and is only included when this riglet is selected.

## Quick start

- Never run `/ralph ...` with `bash`; it is a Pi slash command.
- If Pi did not intercept a slash command, tell the user to install/reload the extension and rerun it.
- Use `pi list` to verify `npm:@lnilluv/pi-ralph-loop` is installed.
- For a new loop, create a task folder with `RALPH.md`, then tell the user to run `/ralph --path ./task`.
- For a smoke test, use `pi -p "/ralph --path ./task"`.

## Workflows

### Start or draft a loop

1. Create or edit the task folder.
2. Add `RALPH.md` with YAML frontmatter and a Markdown body.
3. Include evidence commands, rules, and completion criteria.
4. Prefer one clear task per iteration.

### Configure safely

- Use `snake_case` keys in YAML.
- Add guardrails for blocked commands and protected files.
- Set `completion_promise` only when early stopping is knowable.
- Use `required_outputs` when completion depends on files.

### Operate and stop

- `/ralph-status [path] [--summary]` for deterministic status.
- `/ralph-resume <path>` to continue an existing task.
- `/ralph-stop` to finish the current iteration and stop.
- `/ralph-cancel` to stop immediately.
- `/ralph-archive` to archive run artifacts.

## Advanced references

- [REFERENCE.md](REFERENCE.md): command forms, frontmatter keys, prompt structure, guardrails, and completion-gate behavior.
- [EXAMPLES.md](EXAMPLES.md): ready-to-use task templates.

This riglet supplies the instructions, not the Pi extension executable. Install `npm:@lnilluv/pi-ralph-loop` in the active Pi configuration before using the commands.
