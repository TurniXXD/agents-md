# Codex adapter

Verified against the Codex documentation on skills and custom prompts (November 2026).

## Discovery

| Item | Global | Project |
| --- | --- | --- |
| Instructions | `~/.codex/AGENTS.md` | `AGENTS.md` from the repository root down to the working directory |
| Skills | `~/.agents/skills/<name>/SKILL.md` | `.agents/skills/<name>/SKILL.md` in each directory from the working directory up to the repository root |
| Prompts (deprecated) | `~/.codex/prompts/<name>.md`, invoked as `/prompts:<name>` | not supported |

`CODEX_HOME` overrides `~/.codex`. Codex follows symlinked skill folders. The instruction rows reflect the Codex `AGENTS.md` guide but were not re-checked in this pass; skills and prompts were.

## What the installer does

- Skills go to the shared Agent Skills location (`~/.agents/skills` or `<project>/.agents/skills`), which Pi also reads. One copy serves both runtimes.
- Commands are installed as global custom prompts so `/prompts:plan` and the others work. Codex marks custom prompts as deprecated; the skills are the long-term interface. Invoke them explicitly with `$planning`, `$git-activity`, `$session-handoff`, `$deployment`, `$code-review`, or `$repository-audit`, or let Codex select them from their descriptions.
- Project installs place skills only; there is no project-scoped prompt directory.

## Notes

- Codex has a built-in `/review`; the toolkit's version is `/prompts:review`, so they do not collide.
- To stop Codex from selecting a skill implicitly, add `agents/openai.yaml` with `policy.allow_implicit_invocation: false` to your own copy. The toolkit does not ship runtime-specific metadata in shared skills.
