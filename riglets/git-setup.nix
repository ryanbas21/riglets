self:
{
  lib,
  pkgs,
  riglib,
  ...
}:
{
  # Keep upstream Git tooling, safety rules, and healthcheck, but replace its
  # generated agent identity with includes of the user's host Git config.
  # Git silently skips missing include files, so either config location works.
  imports = [ self.inputs.rigup.riglets.git-setup ];

  config.riglets.git-setup = {
    meta.description = lib.mkForce "Git setup inheriting the host user's Git configuration";

    configFiles = lib.mkForce (
      riglib.writeFileTree {
        git."config" = pkgs.writeText "gitconfig" ''
          [include]
            path = ~/.config/git/config
            path = ~/.gitconfig
          [credential "https://github.com"]
            helper =
            helper = !env -u XDG_CONFIG_HOME gh auth git-credential
        '';
      }
    );
  };
}
