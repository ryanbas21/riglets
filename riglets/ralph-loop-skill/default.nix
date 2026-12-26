self:
{ ... }:
{
  config.riglets.ralph-loop-skill = {
    meta = {
      description = "Operate Pi's Ralph Loop autonomous coding workflow and author safe RALPH.md task definitions";
      intent = "playbook";
      status = "experimental";
      version = "0.1.0";
      whenToUse = [
        "Starting, drafting, resuming, inspecting or stopping a Pi Ralph Loop"
        "Writing RALPH.md task prompts with evidence commands, guardrails and completion criteria"
        "Running long-lived iterative coding tasks with the pi-ralph-loop extension"
      ];
      keywords = [ "pi" "ralph" "autonomous" "coding-loop" "ralph.md" "iteration" ];
    };
    docs = ./docs;
  };
}
