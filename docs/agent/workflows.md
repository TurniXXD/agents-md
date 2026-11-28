# Development workflows

Read this document when work spans several steps or sessions, or when committing, handing off, reviewing, or deploying. Each step names the skill that owns the details; load a skill only when its step applies.

## Lifecycle

```text
Request
  -> Repository inspection
  -> Planning, when necessary          skills/planning      /plan
  -> Task decomposition                skills/planning      /do-todo
  -> Implementation
  -> Verification                      docs/agent/testing-and-done.md
  -> Code review                       skills/code-review   /review
  -> Session handoff or commit         skills/session-handoff, skills/git-activity
                                       /resume-session, /log-session
  -> Deployment, when authorized       skills/deployment    /deploy
  -> Post-deployment verification      skills/deployment
```

The lifecycle adapts to the size of the work:

| Work | Ceremony |
| --- | --- |
| Typo, one-line fix, config value | Inspect, change, run the narrowest check. No plan, task list, or review step. |
| Contained feature or bug fix | Inspect, implement, verify, self-review the diff, commit on request. |
| Multi-module, multi-session, or risky change | `PLAN.md`, `TODO.md`, verification per task, `code-review`, commits per concern, handoff when stopping mid-task. |
| Unfamiliar or inherited repository | `repository-audit` first, then plan from its findings. |

## Persistent state

| File | Owner | Lifetime |
| --- | --- | --- |
| `PLAN.md` | `planning` | The change; marked Superseded when replaced |
| `TODO.md` | `planning` | Until all tasks are Completed or Deferred |
| `HANDOFF.md` | `session-handoff` | One interruption; replaced or deleted after resume |
| `DEPLOY.md` | `deployment` | Permanent project runbook |
| Git history | `git-activity` | Permanent activity log |

Prefer git history and `TODO.md` over new documents. Create `HANDOFF.md` only when they cannot carry the state.

## Authorization boundaries

- Planning and auditing are read-only for source code.
- Commits need approval unless already authorized in the session; pushing is always a separate request.
- Deployment needs an explicit request, a valid `DEPLOY.md`, and production approval in the current session.
- Agents never revert or commit another agent's or person's changes.
