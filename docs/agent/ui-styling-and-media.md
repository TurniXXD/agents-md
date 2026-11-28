# UI, styling, media, and responsive behavior

Read this document for styles, UI primitives, forms, responsive layouts, interaction, animation, assets, or 3D work.

## Styling stack

- New projects use Tailwind CSS v4, shadcn-style components as the UI layer, and Radix primitives as the behavior layer.
- Preserve an existing project's styling stack unless the task authorizes a migration. Do not mix SCSS and Tailwind conventions casually.
- Use `cn` for class composition and CVA for components with meaningful variants. Do not introduce another class-merging utility without need.

## Tailwind and tokens

- Use Tailwind utilities for layout, spacing, sizing, typography, colors, borders, radii, shadows, responsive behavior, and ordinary hover, focus, and open states.
- Use semantic theme variables instead of repeating raw colors, spacing, radii, shadows, transition timings, or breakpoints. Name tokens by purpose, not by a page or raw color.
- One-off geometry may use an arbitrary value. Repeated values become semantic tokens or shared variants.
- Prefer `rounded-card border-border-card bg-card shadow-card` over repeated values such as `rounded-[1.5rem] border-[#dce2fa] shadow-[0_24px_64px_rgba(...)]`.
- Keep UI primitives composable through `className`, `data-slot`, `asChild`, CVA variants, and `cn`.
- Do not use inline `style` for static presentation. Use it only for runtime values such as measured coordinates or typed CSS custom properties.

## CSS Modules and global CSS

- Reserve CSS Modules for complex keyframes, pseudo-element artwork, masks, procedural gradients, orbit paths, multi-element state choreography, or runtime CSS custom properties.
- A CSS Module owns only the artwork or motion that is clearer in CSS; its component keeps layout, spacing, typography, borders, and responsive rules in Tailwind, for example `className={cn("relative grid place-items-center", styles.orbit)}`.
- Do not create a CSS Module for a normal card, grid, section, button, or breakpoint.
- Keep an allowed CSS Module beside its owning component with the same base filename.
- Global CSS holds only the Tailwind import, semantic theme tokens, reset and foundation rules, and documented legacy imports. It is not a destination for page-specific styles.
- Do not add feature selectors to legacy global style files. When touching a legacy selector, move ordinary declarations into the owning component and leave only genuinely global or complex shared motion.

## Legacy SCSS projects

When a project keeps SCSS: use SCSS modules, no plain CSS files, shared tokens and breakpoints in `/web/src/styles`, semantic color variables, and local focused component modules.

## Responsive heroes

- Never place decorative pipeline lines, connector tracks, or square-node dividers in or immediately after a hero. Such motifs may appear between later sections.
- Keep heroes focused on headline, supporting copy, actions, and one relevant visual. Service heroes may have unique artwork that explains the service and stays subordinate to the content.
- On mobile presentation and service pages, hide a decorative right-hand hero visual instead of stacking it below the copy.
- Keep that visual only when it is essential, designed for the compact layout, and covered by a mobile test.

## Hover, focus, scroll, and pointer

- Never move an element upward on hover or focus, including cards, buttons, links, icons, badges, and nested content. No negative vertical translation or `top` changes.
- Hover feedback may change color, border, shadow, opacity, subtle scale or rotation, or an intentional horizontal arrow position while vertical layout stays fixed.
- When touching an existing interaction, remove upward hover movement in the touched UI.
- Use one short card transition. Long easing belongs to illustrative animation, not ordinary feedback.
- Hover and focus communicate the same state. Never make essential information available only on hover.
- Reuse existing scroll-reveal, scroll-aware header, and pointer-reactive helpers instead of parallel implementations.
- Scroll and pointer handlers are passive where appropriate and batch visual updates with `requestAnimationFrame`. Avoid React state updates on every event when refs or CSS variables suffice.
- Clamp and smooth pointer displacement for hero cards and decorative layers.
- Sticky navigation reappears on upward scrolling and stays visible while its menu is open or focus is inside it.

## Forms

- At 950px and below, integrate input labels into the field's top border rather than stacking them above the field.
- Browser autofill, form, and input backgrounds must match.
- Every form uses one shared field pattern and exposes validation, submitting, error, and success states.

## Accessibility

- Use semantic elements: links navigate, buttons act, headings keep hierarchy, form controls have labels and useful autocomplete attributes.
- Icon-only controls have accessible names; decorative icons use `aria-hidden="true"`.
- Dialogs, menus, and overlays support keyboard interaction and visible focus. Let Radix own focus management, keyboard navigation, dismissal, portals, and ARIA state; style its state attributes instead of recreating the behavior.
- Inputs stay associated with labels even when labels overlap the border.
- Preserve visible keyboard focus with semantic focus-ring tokens instead of removing outlines.
- Controls work with keyboard, touch, and pointer input.
- Keep readable contrast in default, hover, focus, open, disabled, and dark-surface states.
- Use mobile-first responsive utilities and verify narrow phone, tablet, desktop, and WebKit when layout or interaction changes.
- Do not hide required content on mobile to make a layout fit; reflow or simplify it. Avoid fixed heights for copy-heavy cards and translated text.

## Motion and media

- Prefer `transform` and `opacity` and avoid layout-heavy interaction effects.
- Every non-essential animation honors `prefers-reduced-motion: reduce` and renders a complete, readable static state.
- Animation must not cause layout shift, obscure controls, block pointer input, or make content depend on JavaScript.
- Keep motion purposeful and lighter on compact or low-power devices.
- Use `next/image` when appropriate, with meaningful alt text and realistic responsive `sizes`.
- Lazy-load non-critical images, video, 3D, and STL assets. Consider download size and memory pressure on smaller devices.

## 3D and performance

- Treat Three.js scenes and STL viewers as progressive enhancements.
- Dynamically import them with `next/dynamic` and disable SSR where appropriate.
- Mount heavy canvases after first paint when possible and load assets only where used.
- Do not add 3D to simple presentation pages unless it materially helps the product.
- Test slower and smaller devices. Reduce DPR, effects, geometry, animation, or asset weight when necessary.
- Provide a simpler visual or non-3D fallback and keep the primary interaction usable when the scene is late or disabled.
