# Frontend structure and components

Read this document when creating or restructuring frontend code.

## Stack and imports

- Use Next.js 16 with App Router and `proxy.ts` instead of `middleware.ts`.
- Use Node.js 22 or newer.
- Use pnpm for installation, scripts, and lockfiles, at the repository-pinned version; new projects default to `pnpm@11.6.0`. Do not use npm or Yarn unless the user requests an exception.
- Use `@/` as the default absolute alias when the project has no established alias convention.
- Use the configured alias for cross-area imports. Relative imports are for sibling or component-private files.
- Do not introduce deep relative imports when an alias exists. Preserve the project's established alias style.
- Use a dedicated `/api` layer for API communication.
- Prefer arrow functions unless a framework API requires a declaration.

## Suggested structure

Organize frontend code by domain or page section and keep route files thin:

```text
/web/src/app/
/web/src/components/ui/
/web/src/components/shared/
/web/src/components/{domain}/
  sections/
  blocks/
  forms/
  hooks/
/web/src/lib/integrations/
/web/src/lib/observability/
/web/src/lib/seo/
/web/src/lib/site/
/web/src/messages/{domain}/
```

- App Router pages validate route parameters, load localized content and metadata, and compose domain components.
- Put page-specific components under the page or domain they serve.
- Promote code to `shared` only after it has proven consumers in several domains. Do not create speculative abstractions.
- Colocate component-private hooks and utilities.
- Organize non-UI code by domain: provider clients in `lib/integrations`, observability in `lib/observability`, SEO in `lib/seo`, shared route definitions in `lib/site`.
- Mirror the feature structure in localized message files with descriptive filenames, never numbered names such as `examples1.ts`.
- In a monorepo, a change for one application must not alter another unless a genuinely shared contract changes.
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

## Naming

- Use kebab-case for filenames and feature folders.
- Use PascalCase for React component and type names, camelCase for hooks, functions, variables, utilities, and helpers.
- Hooks start with `use`. Shared constants that behave as enumerations use descriptive uppercase names.
- Use `index.ts` only for simple re-exports.

## Types

- Treat strict TypeScript as the baseline. Do not introduce `any`, unchecked casts, or duplicate domain shapes to silence the compiler.
- Prefer `type` over `interface` and build shared shapes from canonical base types.
- Give every object parameter a named type: `ComponentNameProps` for props, a descriptive input type for helpers. Never declare an object type inline in a parameter list.
- Keep types near their domain owner and export them only when another module consumes them.
- Keep shared prop types in one canonical module. Do not re-export a type from a component index without a compatibility reason.
- Prefer readonly arrays and literal unions for finite content and route sets; use `satisfies` when it keeps useful inference while checking a contract.

## Components and primitives

- Use Server Components by default. Add `"use client"` only to the smallest leaf that needs state, effects, browser APIs, pointer or scroll input, or a client-only primitive. Never turn a route or large composition into a Client Component for one interactive child.
- Reuse existing UI primitives before creating another button, card, menu, dialog, popover, or form control. Use one shared dialog pattern and shared button and CTA variants.
- For a new accessible interactive primitive, choose in order: existing project shadcn component, a shadcn component adapted to the theme, a Radix primitive styled with Tailwind, and a custom implementation only when neither models the interaction.
- Do not rebuild a primitive from a raw `<button>` with duplicated focus, disabled, color, and spacing classes; use the primitive, for example `<Button asChild><Link href={href}>{label}</Link></Button>`.
- Repeated card families share one primitive and interaction model.
- Keep components small and composable; roughly 300 lines is a warning point, not a quota.
- Keep business logic, provider calls, and parsing out of UI. Use early returns for invalid or unavailable states. Move lifecycle-driven logic to a hook when ownership becomes clearer.
- Avoid unnecessary `useEffect`. Do not use `void` to fire async work inside an effect; use an inner async function with explicit success and failure handling.
- Memoize and use refs only when needed; prefer state for ordinary rendered state.
- Fix primitive behavior in the primitive, not through patches at unrelated call sites. When replacing a primitive, preserve responsive values, state styles, forwarded DOM props, `className`, `style`, `ref`, and `asChild` or `as` support, and validate on mobile.
- Add stable `data-testid` markers to reusable loading and error components used by E2E or visual tests.
- Remove dead code and obsolete files when replacing an implementation. No numbered backups or commented-out alternatives. Comments explain constraints and non-obvious decisions.

## Text and localization

- Use next-intl for all user-facing text and Czech (`cs`) as the default locale unless the project explicitly overrides it.
- Treat every supported locale as an equal product variant. When visible copy changes, update all locales in the same change.
- Brand names, protocol identifiers, schema.org keys, and genuinely language-neutral labels may remain constants.
- Use a namespace per page and a consistent translation-key structure per feature area.
- Do not add inline fallback copy without a clear product reason.

## Routes, static generation, and SEO

- Keep route segments and slugs in shared semantic constants; do not assemble slugs from ad hoc literals in components.
- Localized slugs use one shared locale mapping consumed by page generation, navigation, canonical URLs, alternate-language links, and the sitemap.
- Keep public content pages static: enumerate locale and slug combinations with `generateStaticParams`, call `setRequestLocale` before localized rendering, and keep request-specific data in API routes or client leaves. Do not opt into dynamic rendering for convenience.
- Generate metadata from the same localized copy as the page and preserve canonical and alternate-language URLs.
- Keep structured-data builders in the SEO domain and render them through one shared script component.
- When a public page is added, removed, renamed, hidden, or changes its canonical route, update the sitemap for every locale in the same change, and keep `robots.ts` aligned.
