---
name: repository-audit
description: Audit an unfamiliar, legacy, prototype, or AI-generated repository - architecture, stack, dependencies, security, auth, configuration, build and deploy, tests, data, observability, docs, technical debt, and operational readiness - and return prioritized, evidence-backed findings. Use when inheriting or assessing a codebase; does not recommend rewrites by default.
---

# Repository audit

An audit tells the owner what is true about the system, what is risky, and what to do first. It changes nothing.

## Ground rules

- Read-only. Do not install dependencies, run migrations, start services that mutate state, or contact production. Ask before running anything with side effects.
- Label every finding as **Verified** (seen in code, config, or command output, with the path or command), **Assumption** (inferred, needs confirmation), or **Recommendation**.
- Prefer incremental remediation. Recommend a rewrite only when evidence shows incremental change costs more, and say what that evidence is.
- Scale depth to the system: a prototype needs a short list of blockers, a production system needs operational detail.

## Procedure

1. **Orient.** README, `AGENTS.md` or `CLAUDE.md`, manifests and lockfiles, directory layout, entry points, git history (`git log --oneline -30`, contributors, last activity), CI configuration.
2. **Map architecture.** Components, data flow, external services, boundaries between client and server, and where business logic lives.
3. **Inspect each area** below. Use cheap, local, read-only commands: `rg`, dependency listing, `pnpm audit --prod` or the ecosystem equivalent if it does not modify files, build or test commands only when they are safe and local.
4. **Prioritize** by impact and effort.
5. **Report** using the structure below.

## Areas

| Area | Look for |
| --- | --- |
| Technology stack | Framework and runtime versions, end-of-life versions, mixed package managers |
| Dependencies | Known vulnerabilities, abandoned packages, duplicate libraries for one job, unpinned critical deps |
| Security | Input validation, injection, secrets in repo or history, CORS, CSP, headers, file uploads, SSRF |
| Authentication and authorization | Session handling, server-side authorization checks, role model, admin routes, token storage |
| Configuration | Environment validation, `.env.example` completeness, client exposure of private values, per-environment drift |
| Build and deployment | Reproducible build, CI gates, deployment mechanism, runbook, rollback path |
| Testing | What is covered, whether tests run and pass, critical paths without tests, flaky or skipped tests |
| Database | Schema ownership, migrations, indexes for hot queries, backups, data access isolation |
| Observability | Error tracking, structured logs, health checks, alerting, PII in logs |
| Documentation | Setup instructions that work, architecture notes, ownership |
| Technical debt | Dead code, copy-pasted modules, unclear ownership, oversized files, TODO clusters |
| Operational readiness | Health endpoint, graceful shutdown, resource limits, rate limiting, incident path |

## Report structure

1. **Summary:** what the system is, its maturity, and the three most important findings.
2. **Verified facts:** stack, architecture sketch, how to build and test (with results if run).
3. **Findings:** a table ranked by priority.

   | ID | Area | Finding | Evidence | Impact | Effort | Priority |
   | --- | --- | --- | --- | --- | --- | --- |
   | A1 | Security | ... | `path:line` or command | ... | S/M/L | P0-P3 |

   P0: fix before further use in production. P1: next iteration. P2: planned. P3: opportunistic.
4. **Assumptions to confirm:** with who can confirm them.
5. **Recommended sequence:** quick wins first, then structural work, each tied to finding IDs.
6. **Not covered:** areas skipped and why.

Offer to turn the recommended sequence into a `PLAN.md` with the `planning` skill.
