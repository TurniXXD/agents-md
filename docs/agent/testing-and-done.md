# Testing and completion

Read this document when behavior changes or before handing off a project.

## Test ownership

- Tests live in the nearest local `__tests__` folder for their module, component, service, or utility.
- Every utility has a unit test and every form has an E2E test.
- Use Jest for unit tests and Playwright for E2E tests.
- Add visual regression coverage for layout, spacing, typography, navigation, responsive behavior, or visual hierarchy changes. Smoke tests are insufficient.
- Cover desktop and mobile when breakpoint behavior differs.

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

Keep model-visible output below roughly 10,000 tokens or 40KB. Summarize success; for failures keep the useful beginning and end plus a path to the full log.

## Done criteria

Apply only criteria relevant to the project and change:

- Mobile layout and accessible keyboard behavior are checked.
- Slower and smaller devices are checked for 3D, forms, or heavy media.
- User-facing strings use translations and no inline fallback copy is added without a product reason.
- Imports use configured aliases across areas; barrels contain no duplicate exports.
- Shared prop types have one canonical owner.
- Migrated primitives preserve responsive behavior and avoid mobile overflow.
- Shared SCSS variables cover breakpoints and semantic colors.
- Heavy 3D or STL code is absent from the initial page bundle.
- Loading, empty, error, and populated states are covered where applicable.
- TypeScript passes after import or path refactors.
- Generated output, logs, secrets, local environment files, and test artifacts are not committed.
