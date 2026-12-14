self:
{ pkgs, ... }:
{
  config.riglets.obsidian = {
    meta = {
      description = "Official Obsidian skills for Markdown, Bases, Canvas, CLI, sync, web extraction and templates";
      intent = "toolbox";
      disclosure = "lazy";
      status = "stable";
      version = "0.1.0";
      whenToUse = [
        "Creating or editing Obsidian Markdown, Bases or Canvas files"
        "Searching, reading or managing notes in an Obsidian vault"
        "Syncing or publishing vaults with Obsidian Headless"
        "Extracting readable Markdown from web pages"
        "Rendering templates from structured data"
      ];
      keywords = [ "obsidian" "notes" "markdown" "bases" "canvas" "cli" "vault" "skills" ];
    };

    # rigup expects one mainDocFile at the root of each riglet's docs.
    # Keep the upstream skill directories intact and add a small index that
    # directs the agent to the relevant upstream SKILL.md.
    docs = pkgs.runCommandLocal "obsidian-skills-docs" { } ''
      mkdir -p $out
      cp -R ${self.inputs.obsidian-skills}/plugins/obsidian/skills/. $out/

      cat > $out/SKILL.md <<'EOF'
      ---
      name: obsidian
      description: Choose and follow the official Obsidian skills for Markdown, Bases, Canvas, CLI, vault sync, web extraction, and templates.
      ---

      # Obsidian skills

      This riglet exposes the official skills from
      [obsidianmd/obsidian-skills](https://github.com/obsidianmd/obsidian-skills).
      Read the relevant upstream skill's `SKILL.md` before working on that
      kind of Obsidian content. Keep paths relative to this directory.

      | Skill | Use for | Main documentation |
      | --- | --- | --- |
      | `obsidian-markdown` | Obsidian Markdown, wikilinks, embeds, callouts and properties | `obsidian-markdown/SKILL.md` |
      | `obsidian-bases` | Bases files, views, filters, formulas and summaries | `obsidian-bases/SKILL.md` |
      | `json-canvas` | JSON Canvas files, nodes, edges, groups and connections | `json-canvas/SKILL.md` |
      | `obsidian-cli` | Obsidian vault CLI, plugins and themes | `obsidian-cli/SKILL.md` |
      | `obsidian-headless` | Headless vault sync and publishing | `obsidian-headless/SKILL.md` |
      | `defuddle` | Extracting clean Markdown from web pages | `defuddle/SKILL.md` |
      | `knap` | Rendering Markdown templates from JSON or CSV | `knap/SKILL.md` |

      These are the upstream skill files, not locally rewritten copies. Consult
      any references linked by the selected skill when it asks you to.
      EOF
    '';
  };
}
