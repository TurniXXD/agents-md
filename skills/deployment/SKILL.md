---
name: deployment
description: Deploy only through the project's DEPLOY.md runbook - read it, inspect repository state, run the verification gate, show deployment impact and migrations, require explicit approval for production, run the documented release, verify, and report rollback options. Use for /deploy, release questions, or writing a DEPLOY.md. Works with any provider.
---

# Deployment

Deployment is an outward-facing, often irreversible action. The runbook decides what is allowed; this skill adds discipline around it.

## Preconditions

- Find `DEPLOY.md` at the repository root, or the path the project's `AGENTS.md` names.
- If it is missing, or has no Release section for the requested environment, stop. Offer to draft one from [templates/DEPLOY.md](templates/DEPLOY.md) with the user. Do not guess or invent commands, hosts, or credentials, and never run a production action that the runbook does not document.
- Never deploy automatically after implementation or after committing. Deployment starts only from an explicit request.

## Flow

1. **Identify the target.** Confirm the environment the user means. An ambiguous request defaults to asking, not to production.
2. **Inspect state.** `git status --short --branch`, current SHA and subject, upstream status, and whether the branch matches the environment's branch in `DEPLOY.md`. A dirty tree or wrong branch stops the flow; offer the `git-activity` flow for uncommitted work.
3. **Find the baseline.** Determine what is currently deployed: a release tag, provider status command from the runbook, or the last deploy commit. If it cannot be determined, say so and diff against the upstream branch instead.
4. **Assess impact.** Match `git diff --name-only <baseline>..HEAD` against the runbook's impact table. Call out:
   - Migrations, and whether they must run before or after release and whether they are reversible.
   - Changes to `.env.example` or other configuration contracts that need values in the target environment.
   - Dependency, infrastructure, or Docker changes.
5. **Verify.** Run the verification gate exactly as documented. On failure stop and show the useful start and end of the output.
6. **Confirm.** Present target, SHA and subject, impact, required pre-steps, expected downtime, and rollback command. Production and any environment the runbook marks as needing approval require an explicit yes in the current session. Approval for one release does not cover the next.
7. **Release.** Run only the documented command for that environment. Do not add flags, retry with variations, or substitute another mechanism if it fails.
8. **Verify after release.** Run every documented health check. Read the observability sources the runbook names when a check fails.
9. **Report.** Released SHA, environment, check results, steps from the impact table still pending, and on failure the documented rollback options. Do not run a rollback without approval unless the runbook explicitly says rollback is automatic.

## Provider notes

The runbook is authoritative; these notes only help write one.

- **GitHub Actions:** release is usually `gh workflow run <file> --ref <branch>` followed by `gh run watch`. Pushing a tag can also be the release; say so explicitly.
- **Vercel:** production often deploys on merge to the production branch; a CLI release is `vercel deploy --prod`. Prefer the Git integration when the project uses it.
- **Docker Compose:** `docker compose -f <file> pull && docker compose -f <file> up -d`, then a health check and `docker compose ps`.
- **Komodo:** deploy the named stack or deployment through its UI, CLI, or API as the runbook describes; verify through its status and the app health endpoint.
- **Self-hosted (systemd, SSH):** the runbook lists exact commands, the host alias from SSH config, and forbidden actions.

## Writing DEPLOY.md

- Keep it a runbook, not prose: environments, gate, release commands, checks, rollback, impact table, approvals.
- Reference credentials by location only. Never store secrets, tokens, or private keys in it.
- Add an impact row whenever a release needed a step nobody wrote down.

Runbook-driven release and the impact table are adapted from [chemix/architect](https://github.com/chemix/architect) (MIT).
