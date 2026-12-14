The repository root's default devShell loads the `ryan-agents` rig through direnv.
At the start of a session, read the manifest at `$RIG_MANIFEST`. It lists the available riglets and where their docs are.

For language-specific tools, enter the corresponding rig explicitly (for example, `rigup shell .#typescript` or `rigup shell .#haskell`).
