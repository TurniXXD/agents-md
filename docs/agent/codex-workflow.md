# Token-efficient Codex workflow

Read this document for long, exploratory, tool-heavy, or multi-stage work. Optimize tokens per completed task, not tokens per call.

## Chat boundaries

- Give each chat one coherent objective.
- Start a fresh chat when the objective is complete or the scope becomes unrelated.
- At a milestone within the same objective, write a checkpoint with `docs/agent/session-checkpoint-template.md` and compact only when active context is large.
- Keep current decisions, active files, verification state, and remaining work. Drop superseded reads, resolved failures, and intermediate speculation.

## Supplying context

- Point to repository paths instead of pasting full files.
- Mention a skill by name; do not paste its `SKILL.md` when the host can load it.
- Keep prompts to outcome, scope, constraints, and acceptance criteria.
- Store large notes, command logs, and reports in files. Carry only their path and a short summary.

## Reading and tools

- Use `rg` or `rg --files` to narrow candidates before opening files.
- Batch independent reads and searches in one tool round.
- Do not reread unchanged files.
- Exclude dependencies, builds, coverage, test results, generated assets, and VCS internals unless the task investigates them.
- Prefer a project CLI over an equivalent MCP tool.
- Enable external plugins or MCP servers only for tasks that use them. Repository guidance does not modify global Codex configuration.
- Use Playwright for local web UI flows. Reserve computer-use automation for native UI or browser state Playwright cannot access.

## Output and loops

- Keep each model-visible observation below roughly 10,000 tokens or 40KB.
- Preserve the beginning, end, exit code, and path to a full long log; truncate the middle.
- Summarize successful lint, typecheck, build, and test runs.
- Do not poll long processes through repeated model turns.
- After five failures of the same operation, stop retrying, summarize evidence, and change approach or request missing input.

## Routing and responses

- Use low or medium reasoning for lookups, focused edits, formatting, lint fixes, and routine verification.
- Use high reasoning for architecture, difficult debugging, broad refactors, and cross-domain decisions.
- Lead with the result. Keep progress updates to decisions, findings, and next actions.
- Reference files instead of reproducing them, and report failed or skipped verification explicitly.
