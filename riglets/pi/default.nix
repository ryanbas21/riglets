self:
{ pkgs, lib, system, config, ... }:
let
  # Rigup does not currently expose a public platform-override hook for Pi.
  # Keep the upstream implementation lookup isolated in one adapter.
  upstreamEntrypoint = import ./upstream-entrypoint.nix;
in
{
  imports = [ self.inputs.rigup.riglets.pi ];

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
    # delegate to Rigup's maintained implementation; on Darwin, omit it
    # because llm-agents does not publish the Pi package there.
    entrypoint = lib.mkIf (lib.hasSuffix "-linux" system) (lib.mkForce (rig:
      upstreamEntrypoint self { inherit pkgs lib system config; } rig
    ));
  };
}
