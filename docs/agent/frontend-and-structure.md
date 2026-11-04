# Frontend structure and components

Read this document when creating or restructuring frontend code.

## Stack and imports

- Use Next.js 16 with App Router and `proxy.ts` instead of `middleware.ts`.
- Use pnpm for installation, scripts, and lockfiles. Do not use npm or Yarn unless the user requests an exception.
- Use `@/` as the default absolute alias when the project has no established alias convention.
- Use the configured alias for cross-area imports. Relative imports are for sibling or component-private files.
- Do not introduce deep relative imports when an alias exists. Preserve the project's established alias style.
- Use a dedicated `/api` layer for API communication.
- Prefer arrow functions unless a framework API requires a declaration.

## Suggested structure

Use page-scoped frontend ownership:

```text
/web/src/components/{page-name}/
  sections/
  blocks/
  ui/
  forms/
  hooks/

/web/src/components/shared/
/web/src/lib/constants/
/web/src/styles/
  tokens/
  mixins/
  globals/
```

- Put page-specific components under the page they serve.
- Put proven cross-page components in `/web/src/components/shared`. Extract a repeated pattern when it gains a second real consumer.
- Colocate component-private hooks and utilities.
- Keep shared prop types in one canonical module. Do not create duplicate public type entry points or re-export a type without a compatibility reason.
- Barrel files contain simple, non-duplicate re-exports only. Do not use barrels to hide unclear ownership.

If a separate backend is justified, organize it by technical responsibility:

```text
/backend/
  api/
  auth/
  db/
    migrations/
    client.ts
    schema.ts
  models/
  repositories/
  services/
  integrations/
  jobs/
  lib/
```

Provider integrations belong in `integrations`. Database access belongs in repositories or isolated data-access modules, not route handlers or UI-facing code.

## Naming and types

- Component folders, component files, and React exports use PascalCase.
- Hooks, utilities, helpers, and non-component files use camelCase. Hooks start with `use`.
- Component styles use the same base filename with `.module.scss`.
- Use `index.ts` only for simple re-exports.
- Prefer `type` over `interface` and build shared shapes from canonical base types.

## Components and primitives

- Use Server Components by default and mark the smallest required Client Component explicitly.
- Keep components small and composable; roughly 300 lines is a warning point, not a quota.
- Keep business logic out of UI. Move lifecycle-driven logic to a hook when ownership becomes clearer.
- Avoid unnecessary `useEffect`. Do not use `void` to fire async work inside an effect; use an inner async function with explicit success and failure handling.
- Memoize and use refs only when needed; prefer state for ordinary rendered state.
- Fix primitive behavior in the primitive, not through patches at unrelated call sites.
- When replacing a primitive, preserve responsive values, pseudo props, default styles, forwarded DOM props, `className`, `style`, `ref`, and `as` support.
- Avoid wrapper layers that change CSS order, layout, or forwarded props.
- Validate migrated primitives on mobile as well as desktop.
- Add stable `data-testid` markers to reusable loading and error components used by E2E or visual tests.

## Text and localization

- Use next-intl for all user-facing text and Czech (`cs`) as the default locale unless the project explicitly overrides it.
- Do not hardcode user-facing strings in components or routes.
- Use a namespace per page and a consistent translation-key structure for each page and feature area.
- Do not add inline fallback copy without a clear product reason.
