self:
{ pkgs, lib, ... }:
let
  nodeGyp = pkgs.writeShellScriptBin "node-gyp" ''
    exec "${pkgs.nodejs}/bin/node" \
      "${pkgs.nodejs}/lib/node_modules/npm/node_modules/node-gyp/bin/node-gyp.js" "$@"
  '';

  # configRoot is XDG_CONFIG_HOME for wrapped rig tools. Pi's own files
  # live under .pi and are materialized by the deployment adapter.
  personalConfig = pkgs.runCommandLocal "pi-personal-config" { } ''
    mkdir -p "$out"
    cp -R ${./config}/. "$out/"
    chmod -R u+w "$out"
    # Herdr is a standalone riglet; do not deploy its config from Pi preferences.
    rm -rf "$out/herdr"

    # Model routing is deployment policy, supplied by an overridable flake input.
    cp ${self.inputs.model-router}/model-router.json \
      "$out/.pi/agent/model-router.json"

    # Preserve the existing personal skill library as part of this riglet.
    mkdir -p "$out/.pi/agent/skills"
    for skill in ${self.inputs.personal-dotfiles}/pi/.pi/agent/skills/*; do
      [ -d "$skill" ] || continue
      ln -s "$skill" "$out/.pi/agent/skills/$(basename "$skill")"
    done
  '';
in
{
  config.riglets.pi-personal = {
    configFiles = personalConfig;

    tools = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      self.inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.rtk
      self.inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.plannotator
      self.inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.plannotator-tui
      (lib.lowPrio pkgs.nodejs)
      nodeGyp
      pkgs.python3
      pkgs.gnumake
      pkgs.gcc
      (lib.lowPrio pkgs.git)
      pkgs.which
    ];

    meta = {
      description = "Personal Pi preferences, extensions, skills and supporting tools";
      intent = "base";
      disclosure = "none";
      status = "stable";
      version = "0.2.0";
      keywords = [ "pi" "personal" "preferences" "extensions" "skills" ];
    };
  };
}
