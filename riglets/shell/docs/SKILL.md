---
name: shell
description: Use zoxide, bat, and fzf for interactive shell navigation, file viewing, and fuzzy selection.
---

# Shell tools

This riglet provides a small, configurable set of interactive shell utilities:

- **zoxide** — smarter directory jumping, exposed as `z` and `zi`.
- **bat** — a syntax-highlighting pager and `cat` alternative.
- **fzf** — a general-purpose command-line fuzzy finder.

Each tool has its own enable option. All three are enabled by default in this repository, but a project can disable any one without losing the others.

## Usage

- Use `z <directory-fragment>` to jump to a frequently visited directory.
- Use `zi` to interactively select a directory.
- Use `bat <file>` to view a file with syntax highlighting and paging.
- Use `fzf` to interactively filter input.

The rig provides Fish startup integration for zoxide and fzf through its rig-local XDG configuration. For Bash or Zsh, add the relevant initialization to the interactive shell startup file:

```sh
# Bash
eval "$(zoxide init bash)"
source <(fzf --bash)

# Zsh
eval "$(zoxide init zsh)"
source <(fzf --zsh)
```

Do not add these lines to non-interactive shell startup paths. The rig only makes the packages available; it does not modify the user's global shell configuration.

## Configuration

Disable individual tools in the rig's `rigup.toml`:

```toml
[rigs.default.config.shell.zoxide]
enable = false

[rigs.default.config.shell.bat]
enable = false

[rigs.default.config.shell.fzf]
enable = false
```

The options are independent. For example, disabling zoxide leaves bat and fzf enabled. An option disables only this riglet's contribution; if another riglet requires the same package, that dependency remains. The existing `git-fzf` riglet requires fzf, so fzf remains installed when `git-fzf` is also selected. See the shell riglet README for complete composition examples.
