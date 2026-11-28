# TODO.md format

`TODO.md` is both a human checklist and a machine-checkable state file. `agents-md todo-lint` enforces the rules marked **(lint)**.

## Structure

```markdown
# TODO: <outcome>

> Source plan: [PLAN.md](PLAN.md)

<summary paragraph>

## Open decisions

## Tasks

### TASK-001: <result-oriented title>

- **Status:** Pending
- **Plan:** [PLAN.md § Section](PLAN.md#section)
- **Depends on:** none
- **Files:** `src/module.ts`
- **Blocker:** <only when Blocked>

<description>

**Acceptance criteria:**

- [ ] <criterion>

**Verification:**

    <commands>

**Notes:**

**History:**

- 2026-01-31: Created from PLAN.md.

## Deferred
```

## Rules

- **(lint)** Task headings are `### TASK-NNN: Title` with at least three digits. IDs are unique.
- **(lint)** Each task has exactly one `- **Status:**` line with `Pending`, `In progress`, `Blocked`, or `Completed`.
- **(lint)** `- **Depends on:**` is `none` or a comma-separated list of existing task IDs. A task cannot depend on itself.
- **(lint)** A `Blocked` task has a `- **Blocker:**` line.
- **(lint)** A `Completed` task has no unchecked `- [ ]` item.
- Titles describe the resulting state: "Profile API returns paginated results", not "Backend".
- `Files` lists only paths confirmed in the repository or explicitly created by the task.
- `Plan` links to the relevant plan heading so readers can recover the reasoning.
- `Notes` belongs to people. Agents may append below existing notes but never rewrite or delete them.
- `History` is append-only. Record status changes, failed verification (command plus short reason), scope changes, and who changed them.
- Do not use `## ` headings inside a task; they end the task.
- Keep non-task material (ideas, backlog, postponed work) under `## Deferred` after the last task.

## Status transitions

| From | To | Condition |
| --- | --- | --- |
| Pending | In progress | Work started |
| In progress | Completed | All criteria checked after running verification |
| any | Blocked | A blocker with impact and unblock path is recorded |
| Blocked | Pending or In progress | The blocker is resolved; History says how |

Concept adapted from the `/do-todo` command in [chemix/architect](https://github.com/chemix/architect) (MIT).
