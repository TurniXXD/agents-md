# Testing and completion

Read this document when behavior changes or before handing off a project.

## Test ownership

- Tests live in the nearest local `__tests__` folder for their module, component, service, or utility.
- Every utility has a unit test and every form has an E2E test.
- Use Jest for unit tests and Playwright for E2E tests.
- Add visual regression coverage for layout, spacing, typography, navigation, responsive behavior, or visual hierarchy changes. Smoke tests are insufficient.
- Cover desktop and mobile when breakpoint behavior differs.
- Add or update the closest test whenever behavior changes.
- Prefer stable assertions on behavior, roles, labels, URLs, and `data-*` state over DOM depth, generated class names, or pixel-perfect timing.
- UI changes cover the relevant mix of keyboard and accessibility behavior, mobile and WebKit layout, reduced motion, localized routes, and navigation, card, or form interaction.
- Provider integration tests use simulated fetchers and never contact real production services.

## Visual regression

- Start from `boilerplate/playwright.visual.config.ts` instead of creating another config.
- The boilerplate begins with `en` only. Adjust the locale matrix and localized paths to the target project's locales.
- Reusable loading and error states expose stable `data-testid` markers.
- Do not save a snapshot while loading is present.
- Do not accept an error-state image as a baseline. Log the failure and let the case retry.
- Provide separate scripts for normal visual checks and intentional baseline updates.

## Verification cadence

1. Run the narrowest check that can disprove the current change.
2. Fix the issue and rerun that focused check.
3. After the last relevant edit, run each required final gate once.
4. Rerun a final gate only after affected code changes or to confirm a specific failure fix.

Before handing off a broad refactor or a dependency or configuration change, run the relevant root lint, format, typecheck, unit-test, build, and E2E commands, plus `git diff --check`.

Keep model-visible output below roughly 10,000 tokens or 40KB. Summarize success; for failures keep the useful beginning and end plus a path to the full log.

## CI and dependencies

- The repository's CI workflow is the source of truth for merge checks; keep local scripts aligned with it.
- CI uses the pinned Node.js and pnpm versions, a frozen lockfile, lint, format check, strict typecheck, unit tests, production build, and relevant Playwright browser coverage.
- Add or update a dependency in the correct workspace package and commit the root lockfile. Do not duplicate a dependency across packages without need.
- Keep development and production build directories separate when the project configures them so. Iterate on the dev server; verify with a production build.

## Done criteria

Apply only criteria relevant to the project and change:

- Mobile layout and accessible keyboard behavior are checked; narrow phone, tablet, desktop, and WebKit when layout or interaction changed.
- Slower and smaller devices are checked for 3D, forms, or heavy media.
- User-facing strings use translations, every changed string is updated in all supported locales, and no inline fallback copy is added without a product reason.
- Imports use configured aliases across areas; barrels contain no duplicate exports.
- Shared prop types have one canonical owner.
- Migrated primitives preserve responsive behavior and avoid mobile overflow.
- Repeated design values use semantic Tailwind tokens or shared variants (shared SCSS variables in legacy SCSS projects).
- Interactive primitives preserve keyboard, focus, dismissal, portal, and ARIA behavior.
- Non-essential animation respects reduced motion and renders a complete static state.
- Heavy 3D or STL code is absent from the initial page bundle.
- Loading, empty, error, and populated states are covered where applicable.
- TypeScript passes after import or path refactors. A refactor also updates tests, content files, sitemap and SEO sources, and removes obsolete files.
- Relevant formatting, lint, tests, build, and `git diff --check` pass.
- Generated output, logs, secrets, local environment files, and test artifacts are not committed.
