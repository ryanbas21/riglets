self:
{ pkgs, riglib, ... }:
let
  fzfGitConfig = riglib.writeFileTree {
    fish.conf.d."fzf-git.fish" = ''
      # Load the upstream fzf-git.sh Fish bindings shipped with this rig.
      set -l fzf_git_config_dir "$XDG_CONFIG_HOME/fzf-git"
      if test -z "$XDG_CONFIG_HOME"
        set fzf_git_config_dir "$HOME/.config/fzf-git"
      end
      if test -r "$fzf_git_config_dir/fzf-git.fish"
        source "$fzf_git_config_dir/fzf-git.fish"
      end
    '';
    fzf-git = {
      "fzf-git.fish" = ./fzf-git.fish;
      "fzf-git.sh" = ./fzf-git.sh;
    };
  };
in
{
  config.riglets.git-fzf = {
    tools = [ pkgs.fzf pkgs.git pkgs.bash pkgs.coreutils ];
    configFiles = fzfGitConfig;

    meta = {
      description = "fzf Git object pickers and shell bindings from junegunn/fzf-git.sh";
      intent = "toolbox";
      status = "stable";
      version = "0.1.0";
      whenToUse = [
        "Browsing Git branches, including remote-tracking branches"
        "Selecting files, tags, remotes, commits, stashes, reflogs or worktrees with fzf"
      ];
      keywords = [ "git" "fzf" "branches" "fish" "bash" "zsh" ];
    };

    docs = riglib.writeFileTree {
      "SKILL.md" = ''
        ---
        name: git-fzf
        description: Browse Git branches, commits, tags and other objects with fzf shell bindings.
        ---

        # fzf Git bindings

        This riglet packages the upstream [junegunn/fzf-git.sh](https://github.com/junegunn/fzf-git.sh)
        scripts at commit `8bc490b082d7cf5d6bcf1cc7dd3391e4bf52bafa`, along with fzf, Git, Bash and coreutils.

        In Fish, the rig's `fish/conf.d/fzf-git.fish` automatically sources the
        upstream Fish bindings when the rig's XDG config is active.

        In Bash or Zsh, source the provided script from your shell startup file:

        ```sh
        source "''${XDG_CONFIG_HOME:-$HOME/.config}/fzf-git/fzf-git.sh"
        ```

        The key chord is `Ctrl+G`, followed by another key. In particular,
        `Ctrl+G`, then `Ctrl+B` opens the branch picker. The upstream picker
        starts with local branches; press `Alt+A` inside it to show all
        branches, including remote-tracking branches.

        Other pickers cover files, tags, remotes, commit hashes, stashes,
        reflogs, worktrees and all refs. Git 2.42 or newer is required for the
        all-refs picker. The upstream scripts and MIT license are included
        unmodified.
      '';
    };
  };
}
