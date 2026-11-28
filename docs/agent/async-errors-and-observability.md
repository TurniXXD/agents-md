# Async behavior, errors, and observability

Read this document for asynchronous UI, API failures, logging, or Sentry work.

## Async and errors

- Every async path handles failures explicitly. Do not ship silent failures.
- Every async UI surface defines loading, empty, error, and populated or success states.
- Handle application errors centrally and log useful operational context.
- Route unsuccessful API results through the shared error-response abstraction.
- Expected client rejections are warnings; provider, configuration, and server failures are exceptions.
- Report handled failures through the centralized API error helper and logger, not isolated `console.error` paths.
- External requests have an explicit timeout, intentional cache behavior, and useful redacted error context.

## Sentry

When Sentry is enabled, use the complete centralized pattern in `boilerplate/sentry/README.md`.

- Route controlled errors, warnings, and debug cases through the shared logger instead of scattered direct capture calls.
- Keep base options, ignored-error filtering, replay policy, and section tagging centralized.
- Configure browser, Node.js, and Edge runtimes plus App Router registration and `captureRequestError`.
- Keep `sendDefaultPii` disabled.
- Do not enable Session Replay, tracing, or PII collection unless the product requires it and consent and privacy documentation cover it.

## Sensitive diagnostics

Never attach form values, email addresses, request bodies, cookies, authorization headers, Turnstile tokens, signed referral values, secrets, or raw provider bodies.

Use bounded operational metadata such as endpoint, status, error code, field names, provider status, and boolean configuration flags. Redact provider response bodies and expose only safe, flat, named diagnostic fields.
