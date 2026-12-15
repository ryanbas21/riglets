# This adapter is intentionally the only place that reaches into Rigup's
# internal Pi module import structure. Rigup does not currently expose the
# entrypoint as a public option that can be platform-overridden. If that
# upstream structure changes, update this adapter and validate Linux/Darwin.
#
# Keep this integration isolated rather than duplicating Rigup's maintained
# Pi entrypoint implementation in this repository.
self:
{ pkgs, lib, system, config }:
let
  upstreamPi = self.inputs.rigup.riglets.pi;
  upstreamPiModule = (builtins.head (lib.flatten upstreamPi.imports)) {
    inherit pkgs lib system config;
  };
in
upstreamPiModule.config.entrypoint
