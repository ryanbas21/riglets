# Shell riglet

The `shell` riglet adds a small set of useful interactive command-line tools to a rig. It is designed as a **composable baseline**, not as an indivisible shell setup.

| Tool | What it adds | Default |
| --- | --- | --- |
| `zoxide` | Smarter directory navigation (`z`, `zi`) | Enabled |
| `bat` | Syntax-highlighted file viewing | Enabled |
| `fzf` | General-purpose fuzzy finder | Enabled |

Each tool is controlled independently through the rig's configuration. This means a project can use the standard shell setup, remove only the tools it does not want, or build a very small shell environment.

## Add it to a rig

Add `shell` to the list of Riglets from this repository in your project's `rigup.toml`:

```toml
[rigs.default.riglets]
my-riglets = ["typescript", "shell"]
```

Replace `typescript` with the language or other riglets your project uses. The repository's project templates include `shell` by default.

## Enter the development environment with Fish

Nix's `nix develop` starts Bash by default. It does not automatically select the shell in your `$SHELL` environment variable, even when Fish is your login shell.

To use the rig's tools and Fish integrations in an interactive Fish session, run this from the project directory:

```sh
rigup build .
nix develop --command fish
```

The `rigup build .` step builds the configured rig. The second command enters the Nix development environment and starts Fish inside it. You can also run `nix develop --command fish` directly if the rig has already been built. Nix searches parent directories for the flake, so this also works from a project subdirectory.

Once Fish starts, the rig-local Fish configuration initializes zoxide's `z` and `zi` functions and fzf's key bindings and completions. For example:

```fish
z src
```

If you run plain `nix develop`, you will get Bash instead; Fish-specific commands such as `zoxide init fish | source` will not work in that Bash session. Start Fish with `nix develop --command fish` rather than evaluating Fish initialization in Bash.

## Opt out of individual tools

All tools are enabled by default. Disable only the ones you do not want:

```toml
[rigs.default.config.shell.zoxide]
enable = false

[rigs.default.config.shell.bat]
enable = false
```

This example keeps fzf while removing zoxide and bat. To disable fzf as well:

```toml
[rigs.default.config.shell.fzf]
enable = false
```

You can also disable all three without removing the riglet:

```toml
[rigs.default.config.shell.zoxide]
enable = false

[rigs.default.config.shell.bat]
enable = false

[rigs.default.config.shell.fzf]
enable = false
```

Keeping the riglet in the composition makes the available shell-tool defaults explicit and lets you re-enable a tool with a one-line change. An option disables only this riglet's contribution: if another riglet also requires a package, that dependency remains. In particular, the existing `git-fzf` riglet depends on fzf, so fzf remains installed whenever `git-fzf` is in the same rig.

## Shell integration

The rig provides Fish integration in its rig-local XDG configuration:

- zoxide initializes the `z` and `zi` functions.
- fzf enables its Fish key bindings and completion.

For Bash or Zsh, add the following to the relevant **interactive** startup file:

```sh
# Bash
eval "$(zoxide init bash)"
source <(fzf --bash)

# Zsh
eval "$(zoxide init zsh)"
source <(fzf --zsh)
```

These snippets are intentionally not written into a user's global dotfiles. The rig provides reproducible packages and Fish integration without taking ownership of the host's shell startup files.

## Notes

- `bat` is provided as `bat`; the rig does not globally alias `cat` to `bat`.
- `zoxide` is the package behind the familiar `z` command. The `z` function is supplied by shell initialization.
- `fzf` is independent from the existing `git-fzf` riglet. Use `git-fzf` when you also want the Git-specific pickers and key chord bindings. Because `git-fzf` requires fzf, disabling `shell.fzf.enable` does not remove fzf from a rig that still includes `git-fzf`.
