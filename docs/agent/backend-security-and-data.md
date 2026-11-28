# Backend, security, data, and environments

Read this document for backend scope, API access, authentication, state, validation, environments, or dependencies.

## Backend decisions

- Do not create a Python or other separate backend by default.
- Presentation sites, landing pages, and mostly static marketing sites remain frontend-only.
- Do not add authentication or authorization to a simple presentation site.
- Add a backend only for a product requirement that Next.js server capabilities cannot handle cleanly. State that reason first.
- When a backend exists, keep services, repositories, models, integrations, and database access in their technical owners.

## Privacy and state

- Public presentation sites and e-shops cannot store data in cookies or `localStorage` before consent.
- Internal or clearly authenticated applications may define a different documented policy.
- Use Zustand only when local component state is insufficient.
- Use next-auth when authentication is part of the product.

## API and validation

- Use React Hook Form with Zod for forms.
- Treat all client input as untrusted and validate every entry point with Zod.
- Protect server actions and other server-side entry points.
- Use typed API clients. Prefer generated Swagger types and generated queries when a schema exists.
- Never call `fetch` directly inside React components.
- Keep providers in integration modules and database access in repositories or isolated data modules.

## API routes and integrations

- Treat every API payload as untrusted. Validate and normalize it in a domain module before calling providers.
- Keep anti-abuse controls such as Turnstile verification, honeypots, and rate limiting on public form endpoints.
- Never trust referral identity, source paths, or attribution supplied directly by a browser.
- Keep provider clients in `lib/integrations`; route handlers orchestrate them and translate failures into one shared API response contract.
- Preserve CSP and security headers. A new external script, frame, image, or connection gets the narrowest corresponding CSP change.

## Environment and secrets

- Validate environments at startup with T3 Env and Zod.
- Keep public and private variables separate. Never ship secrets in client code, and never give a server secret a public prefix.
- Keep `.env` files out of Git; example files contain placeholders only.
- Keep secrets out of build output, client bundles, test artifacts, logs, Sentry context, and command output.
- Add every introduced variable to the relevant `.env.example`, including only variables the project uses.
- Environment-contract changes update validation, examples, documentation, and affected deployment environments together.

## Library policy

- Do not introduce a library unless necessary.
- Reuse the project's design system, tokens, helpers, primitives, and established patterns first.
- Keep migration compatibility layers isolated and marked.
- Do not add new behavior to deprecated abstractions when the project is moving away from them.
- Prefer simple solutions and avoid premature optimization.
