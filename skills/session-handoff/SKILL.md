---
name: session-handoff
description: Write a minimal, verifiable HANDOFF.md so another agent, model, account, or session can continue the work, and resume from one by checking every claim against the actual repository first. Use before ending a long session, switching runtimes, or when asked to resume previous work.
---

# Session handoff

A handoff transfers state, not conversation. The repository is the source of truth; the handoff only points at it.

## Decide whether a handoff is needed

Skip `HANDOFF.md` when commits plus an up-to-date `TODO.md` already tell the next session what is done, what is next, and what failed. Write one when there is uncommitted work, an unfinished investigation, failing verification, a decision not yet recorded anywhere, or the next session will run on another runtime or machine.

## Write a handoff

1. Collect facts: `git status --short --branch`, `git log --oneline -10`, `git stash list`, the current worktree path, and the verification commands run this session with results. `agents-md snapshot --json` collects most of these when the toolkit CLI is installed.
2. Start from [templates/HANDOFF.md](templates/HANDOFF.md). Fill only what is true and useful. Reference `TODO.md` task IDs and `PLAN.md` sections instead of restating them.
3. Record verification honestly: passed, failed with the short reason and log path, or not run.
4. Name uncommitted changes that belong to someone else so the next session does not commit or revert them.
5. End with one recommended next action.

Never write credentials, API keys, tokens, cookies, connection strings, personal data, or transcripts into a handoff. Replace a sensitive value with where it can be found, such as "token in 1Password vault Dev".

Overwrite the previous `HANDOFF.md` instead of accumulating dated copies; git history keeps old versions if the file is committed. Commit it only when the user wants cross-machine continuation; otherwise keep it local.

## Resume from a handoff

Treat every statement as a claim to check, not a fact.

1. Read `HANDOFF.md`, then `TODO.md` and `PLAN.md` if they exist.
2. Compare against reality:
   - Branch and HEAD match, or explain the difference (new commits, rebases, another agent's work).
   - Each "completed" item exists in code or history.
   - Uncommitted changes match the described ones; flag extra or missing changes.
   - Rerun the narrowest verification for anything reported as passing that the next step depends on.
3. Report a short verification summary: confirmed, contradicted, and unverifiable claims.
4. If reality contradicts the handoff in a way that changes the next step, stop and ask before continuing.
5. Continue with the recommended next action only after the check. Update `TODO.md` statuses that turned out wrong and record why in History.
6. When the work is committed and `TODO.md` reflects it, delete the stale local `HANDOFF.md` or replace it with a fresh one at the next stop. Ask before deleting a committed handoff.
