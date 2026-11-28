---
name: git-activity
description: Turn session work into safe, well-grouped local commits whose messages explain why, what, how it works now, and what was verified. Use when committing non-trivial work, running /log-session, or splitting a mixed working tree. Never pushes or deploys.
---

# Git activity

Git history is the project's durable activity log. Write each commit for a reader who has the diff but not the conversation.

## Hard rules

- Never stage everything blindly. Stage explicit paths after reading their diff. No `git add -A`, `git add .`, or `git commit -a`.
- Never include changes you did not make in this session unless the user says they belong to the commit. Pre-existing and other agents' changes stay untouched: do not stage, revert, stash, reset, or reformat them.
- Never rewrite published history (`rebase`, `commit --amend` of pushed commits, `reset --hard`, `push --force`) without explicit authorization for that exact operation.
- Never push, open a pull request, or deploy as part of committing.
- Do not use destructive commands (`git checkout -- .`, `git clean -fd`, `git stash drop`) as a shortcut to a clean tree.
- Commit only after the user approves the proposal, unless they already explicitly authorized committing in this session.

## Flow

1. **Survey.** Run `git status --short --branch`, `git diff`, `git diff --staged`, and `git log --oneline -20`. When the toolkit CLI is installed, `agents-md snapshot --json` gives the same facts in one call. Note the branch, upstream, and whether this is a linked worktree (`git rev-parse --git-common-dir` differs from `--git-dir`).
2. **Attribute changes.** Separate this session's changes from pre-existing ones. Use what you know from the session; when unsure, ask instead of guessing. Already-staged changes you did not stage are someone else's intent: leave them as they are and mention them.
3. **Check safety.** For each candidate file, reject or flag:
   - Secrets and local configuration: `.env*` other than `.env.example`, keys (`*.pem`, `*.key`, `id_rsa*`), credentials files, tokens in diffs (`AKIA`, `ghp_`, `sk-`, `xox`, `-----BEGIN`).
   - Generated output and artifacts: build folders, coverage, test results, logs, `.DS_Store`, large binaries.
   - Lockfile changes without a matching manifest change.
4. **Group.** One concern per commit. Propose an order where each commit builds and passes checks on its own when practical. Use `git add -p` only when a file mixes concerns and the user agrees.
5. **Verify.** Run the project's gate for the change type (from `DEPLOY.md`, `AGENTS.md`, README, or package scripts) if it has not run since the last edit. Report failures before proposing commits.
6. **Propose.** For each commit show subject, body, and file list. List files intentionally left out and why.
7. **Commit after approval.** Stage by path, commit with a heredoc so the body keeps its formatting, then show `git status --short` and `git log --stat -1` for each commit.
8. **Report follow-ups.** If `DEPLOY.md` exists, match committed paths against its impact table and say which steps now apply. Do not run them.

## Message shape

Follow the repository's subject convention from `git log`. If it uses Conventional Commits, keep them; otherwise use `area: imperative summary`. Keep the subject at most about 60 characters, without a trailing period.

```text
<subject>

Why:
<problem, constraint, or request that drove the change>

What:
- <change grouped by intent; mark new files with (new)>

How it works now:
<behavior after this commit, in a short paragraph>

Verified:
- <command and result; say what was not run>

<Co-Authored-By trailer when an agent co-authored the change>
```

Small commits may collapse the body to a sentence. Add `Deploy notes:` only when release needs a step beyond the normal flow, and `Follow-ups:` for known gaps. Use the attribution trailer the runtime supplies; otherwise name the model that wrote the change. Never invent a reason, test run, or ticket reference.

## Parallel agents and worktrees

- Prefer one worktree per agent for parallel work. Create worktrees inside the repository's documented worktree location; do not create sibling checkouts outside the repository unless the project says so.
- Before committing, confirm the current branch is the one this session owns. If another agent is active on the same checkout, commit only your files and leave theirs.
- If the main checkout is on another branch or has others' uncommitted changes, do not switch branches or stash. Ask, or use a separate worktree.
- At the end of worktree work, report what remains uncommitted in it.

Message shape and the log-session flow are adapted from [chemix/architect](https://github.com/chemix/architect) (MIT).
