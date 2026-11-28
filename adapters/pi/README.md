# Pi adapter

Verified against the pi coding agent documentation (`packages/coding-agent/docs` in badlogic/pi-mono, November 2026).

## Discovery

| Item | Global | Project |
| --- | --- | --- |
| Instructions | `~/.pi/agent/AGENTS.md` or `CLAUDE.md` | `AGENTS.md` or `CLAUDE.md` in the working directory and its parents |
| Skills | `~/.pi/agent/skills/`, `~/.agents/skills/` | `.pi/skills/`, `.agents/skills/` from the working directory up to the repository root |
| Prompt templates | `~/.pi/agent/prompts/<name>.md`, invoked as `/<name>` | `.pi/prompts/<name>.md` (after project trust) |

`PI_CODING_AGENT_DIR` overrides `~/.pi/agent`.

## What the installer does

- Skills go to the shared `.agents/skills` location, also used by Codex, so no Pi-specific copy is needed.
- Commands become prompt templates: `/plan`, `/do-todo`, `/log-session`, `/resume-session`, `/review`, `/audit`, `/deploy`. They use `$ARGUMENTS`, which Pi supports.
- Skills can also be forced with `/skill:<name>`.

## Notes

- Pi keeps the first skill when names collide and prints a warning. If you already have a skill with a toolkit name under `~/.pi/agent/skills`, remove or rename one of them.
- Project prompt templates and project skills load only after you grant project trust.
- Run `/reload` in an active session after installing or updating.
