self:
{ pkgs, lib, ... }:
let
  nodeGyp = pkgs.writeShellScriptBin "node-gyp" ''
    exec "${pkgs.nodejs}/bin/node" \
      "${pkgs.nodejs}/lib/node_modules/npm/node_modules/node-gyp/bin/node-gyp.js" "$@"
  '';

  personalConfig = pkgs.runCommandLocal "pi-personal-config" { } ''
    mkdir -p "$out"
    cp -R ${./config}/. "$out/"
    chmod -R u+w "$out"
    cp ${self.inputs.model-router}/model-router.json \
      "$out/.pi/agent/model-router.json"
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
      (lib.lowPrio pkgs.git)
      nodeGyp
      pkgs.python3
      pkgs.uv
      pkgs.gnumake
      pkgs.gcc
      pkgs.which
    ];

    docs = ./docs;

    meta = {
      description = "Personal Pi preferences, extensions and supporting tools";
      intent = "base";
      disclosure = "eager";
      status = "stable";
      version = "0.2.0";
      keywords = [ "pi" "personal" "preferences" "extensions" ];
    };
  };
}
