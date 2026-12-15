---
name: herdr
description: Use Herdr to manage terminal workspaces, tabs, panes and agent sessions.
---

# Herdr

This riglet provides the Herdr terminal workspace manager and this repository's
personal Herdr configuration. Herdr is independent of the Pi harness: compose
this riglet whenever you want Herdr, whether or not the same rig includes Pi.

## Configuration

The riglet installs `config.toml` at
`${XDG_CONFIG_HOME:-$HOME/.config}/herdr/config.toml`.

The configuration preserves the existing personal setup, including the
Tokyo Night theme, agent navigation bindings, priority-sorted agent sidebar,
Herdr toast delivery, and plugin actions for Herdr Plus, Sessionizer,
Undo Close, Reviewr, Herdr Nvim, Drovr and the command palette.

Plugin-action bindings refer to plugins by their registered plugin/action IDs.
Make sure the corresponding Herdr plugins are installed and enabled in your
Herdr environment; the configuration does not install those plugins itself.

## Platform support

The Herdr package is currently included on Linux, matching the platform
availability of the upstream `llm-agents.nix` package. The configuration is
still available as part of the riglet on other systems.
