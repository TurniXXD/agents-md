# DEPLOY.md

Operational runbook read by the `deployment` skill and `/deploy`. Agents run only commands written here. Never store credentials, tokens, or private hostnames that must stay secret; reference the secret store instead.

## Environments

| Environment | Branch or ref | URL or host | Mechanism | Approval |
| --- | --- | --- | --- | --- |
| preview | any PR | <preview URL pattern> | <e.g. Vercel Git integration> | none |
| production | `main` | <https://example.com> | <e.g. GitHub Actions `deploy.yml`> | explicit user confirmation |

## Required permissions

- <Role, CLI login, or access needed. Say where credentials come from, for example "1Password vault Ops" or "GitHub environment secrets". Never paste values.>

## Verification gate

Must pass before any deployment:

```bash
<pnpm lint && pnpm test && pnpm build>
```

## Build

```bash
<build command, or "built by CI">
```

## Environment variables

- Contract: `.env.example`. A new variable there needs to exist in every target environment before release.
- Set through: <provider dashboard, `vercel env`, Komodo stack, secret store>.

## Database migrations

- Location: `<migrations/>`
- Apply: `<command>`. Runs <before | after> the release.
- Backward compatibility rule: <e.g. expand, then contract>.

## Release

One section per environment that agents may release. Omit an environment to forbid agent releases there.

### production

- **Command:** `<exact command>` <!-- e.g. `gh workflow run deploy.yml --ref main`, `docker compose -f compose.prod.yml up -d --pull always` -->
- **Verify:** `<health check command>` returns `<expected>`
- **On failure:** `<log command>`; then follow Rollback
- **Never:** <actions agents must not take, e.g. "run migrations by hand", "restart the database">

## Health checks

- `<curl -fsS https://example.com/api/health>` returns 200.

## Observability

- Errors: <Sentry project or dashboard name>
- Logs: <where and how to read them>

## Rollback

```bash
<exact rollback command or provider procedure>
```

<Data rollback notes, if migrations are not reversible.>

## Impact by changed files

Match rows against `git diff --name-only <last-release>..HEAD`.

| Paths | Impact | Required step |
| --- | --- | --- |
| `src/**`, `package.json`, lockfile | rebuild and release | Release |
| `migrations/**` | schema change | apply migration before release |
| `.env.example` | new configuration | add variable to each environment |
| `docs/**`, `*.md`, tests only | none | none |

## Manual approval requirements

- Production releases always need explicit confirmation in the current session.
- <Other approvals, e.g. migrations that drop data need the product owner.>
