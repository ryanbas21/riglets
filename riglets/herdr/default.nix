self:
{ pkgs, lib, riglib, ... }:
{
  config.riglets.herdr = {
    # Herdr reads its configuration from XDG_CONFIG_HOME/herdr/config.toml.
    configFiles = riglib.writeFileTree {
      herdr."config.toml" = ./config.toml;
    };

    # llm-agents currently publishes Herdr for Linux systems only.
    tools = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      self.inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.herdr
    ];

    meta = {
      description = "Herdr terminal workspace manager, personal configuration and keybindings";
      intent = "toolbox";
      status = "experimental";
      version = "0.1.0";
      whenToUse = [
        "Managing terminal workspaces, tabs and panes with Herdr"
        "Running and organizing multiple agent sessions in terminal workspaces"
      ];
      keywords = [ "herdr" "terminal" "workspace" "multiplexer" "agents" "plugins" ];
    };

    docs = ./docs;
  };
}
