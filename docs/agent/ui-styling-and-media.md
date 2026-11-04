# UI, styling, media, and responsive behavior

Read this document for styles, forms, responsive layouts, animation, assets, or 3D work.

## SCSS

- Use SCSS; do not create plain CSS files.
- Keep shared tokens, breakpoints, mixins, and utility functions in `/web/src/styles`.
- Reuse shared breakpoint variables such as `sm`, `md`, `lg`, and `xl` instead of raw media-query values.
- Use semantic color variables such as `primary`, `text`, `background`, `border`, `success`, `warning`, and `error`.
- Reuse spacing, radius, shadow, and z-index tokens when they exist.
- Keep component SCSS modules local and focused.
- Reuse shared button, CTA, field, dialog, and modal patterns before creating page-specific variants.

## Responsive heroes and forms

- On mobile presentation and service pages, hide a decorative right-hand hero visual instead of stacking it below the copy.
- Keep that visual only when it is essential, designed for the compact layout, and covered by a mobile test.
- At 950px and below, integrate input labels into the field's top border rather than stacking them above the field.
- Browser autofill, form, and input backgrounds must match.
- Every form uses one shared field pattern and exposes validation, submitting, error, and success states.

## Accessibility

- Icon-only buttons have accessible names.
- Dialogs, menus, and overlays support keyboard interaction and visible focus.
- Inputs remain associated with labels even when labels overlap the border.
- Do not remove focus outlines without an accessible replacement.

## Motion and media

- Prefer `transform` and `opacity` for animation and avoid layout-heavy interaction effects.
- Keep motion purposeful and lighter on compact or low-power devices.
- Lazy-load non-critical images, video, 3D, and STL assets. Do not eagerly load heavy assets unless critical above the fold.
- Consider download size and memory pressure on smaller devices.

## 3D and performance

- Treat Three.js scenes and STL viewers as progressive enhancements.
- Dynamically import them with `next/dynamic` and disable SSR where appropriate.
- Mount heavy canvases after first paint when possible and load assets only where used.
- Do not add 3D to simple presentation pages unless it materially helps the product.
- Test slower and smaller devices. Reduce DPR, effects, geometry, animation, or asset weight when necessary.
- Provide a simpler visual or non-3D fallback and keep the primary interaction usable when the scene is late or disabled.
