self:
{ pkgs, lib, system, config, ... }:
let
  # Reuse rigup's keyed module wrapper. Flatten its imports to get the
  # upstream Pi module function (already bound to rigup's own self/input
  # context), then capture its maintained entrypoint implementation.
  upstreamPi = self.inputs.rigup.riglets.pi;
  upstreamPiModule = (builtins.head (lib.flatten upstreamPi.imports)) {
    inherit pkgs lib system config;
  };
in
{
  imports = [ upstreamPi ];

  config = {
    riglets.pi = {
      tools = [ pkgs.bun ];
      meta = {
        description = lib.mkForce "Rigup Pi entrypoint on Linux plus Bun runtime; Pi is unavailable on Darwin";
        status = lib.mkForce "stable";
        keywords = [ "pi" "agent-harness" "bun" "rigup" ];
      };
    };

    # Defer the platform test until the entrypoint is invoked. On Linux,
    # delegate to rigup's upstream entrypoint; on Darwin, return no Pi
    # entrypoint because llm-agents does not publish the Pi package there.
    entrypoint = lib.mkForce (rig:
      if lib.hasSuffix "-linux" system
      then upstreamPiModule.config.entrypoint rig
      else null
    );
  };
}
