---
name: planning
description: Plan substantial changes in a repository-grounded PLAN.md and decompose an approved plan into a resumable TODO.md with stable task IDs. Use for multi-file features, migrations, architecture changes, or work spanning sessions. Skip for small fixes and straightforward edits.
---

# Planning

A plan exists so the next person or agent can act without rebuilding context. It is only useful when it describes the repository as it actually is.

## When a plan is worth it

Write `PLAN.md` when at least one is true:

- The change spans several modules, layers, or sessions.
- It changes a public API, data model, migration, deployment, or security boundary.
- There are real options with trade-offs, or the user asked for a plan.

Do not create a plan for a bug fix with a clear cause, a single-file change, or a routine dependency bump. State the intended change in one or two sentences and do it.

## Write or update PLAN.md

1. Read the request, the nearest `AGENTS.md` or `CLAUDE.md`, and any existing `PLAN.md`.
2. Inspect the code the change touches: entry points, data flow, tests, configuration, and conventions. Record file paths you actually opened.
3. Start from [templates/PLAN.md](templates/PLAN.md). Keep sections that apply; delete the rest rather than padding them.
4. Separate facts from assumptions. Anything not confirmed in code goes under Open questions or is labeled as an assumption.
5. Every requirement maps to at least one acceptance criterion, and every acceptance criterion names how it is verified.
6. When updating, preserve the user's edits and decisions. Mark replaced approaches as superseded instead of silently deleting their rationale.

Planning does not implement. Do not edit source files, install dependencies, or commit while planning unless the user explicitly asks.

## Decompose into TODO.md

Use this when a plan is approved, or the user runs `/do-todo`. Follow [references/todo-format.md](references/todo-format.md) and start from [templates/TODO.md](templates/TODO.md).

1. Read the plan and the current code. A task list that ignores existing code is wrong even if it matches the plan.
2. If `TODO.md` exists, merge into it:
   - Keep every existing task ID, title anchor, status, `Notes`, and `History` entry.
   - Update a task in place when its scope changed; append a History line saying what changed and why.
   - Add new work as new IDs after the highest existing one. Never renumber or reuse IDs.
   - A task that the plan no longer needs becomes `Completed` only if its work exists; otherwise move it to `Deferred` with a History line.
3. Order tasks by real technical dependency, not by plan section order.
4. Mark a task `Completed` only when its acceptance criteria are verified in the current repository. Partial work stays `In progress` with the existing part described.
5. Run `agents-md todo-lint TODO.md` when the toolkit CLI is installed. Otherwise check by hand: unique IDs, valid statuses, existing dependency IDs, blocked tasks have blockers, completed tasks have all criteria checked.
6. Keep `PLAN.md` and `TODO.md` consistent. A plan change that affects tasks updates both, or records the mismatch under Open decisions.

## Working through tasks

- Set a task to `In progress` before starting it and record failed verification under History with the command and short reason.
- When blocked, set `Blocked`, add a `Blocker` line with impact and what would unblock it, and move to an independent task.
- After finishing, run the task's verification commands, check its criteria, set `Completed`, and add a dated History line.

## Report

Summarize the number of tasks, blockers, open decisions, and the lint or consistency result. Say explicitly what could not be verified.
