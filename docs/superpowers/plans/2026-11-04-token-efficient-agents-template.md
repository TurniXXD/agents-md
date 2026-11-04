# Token-Efficient Agents Template Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `executing-plans` to implement this plan. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** Turn the central `AGENTS.md` into a compact router while preserving its frontend, backend, boilerplate, testing, and workflow contracts in task-specific references.

**Architecture:** Keep stack defaults and cross-cutting constraints in the always-loaded root file. Move detailed rules into focused documents under `docs/agent` and add a checkpoint-based Codex workflow.

**Tech Stack:** Markdown and the existing repository boilerplate.

**Spec:** Apply the token-optimization recommendations already implemented in `personal-web`.

## Global Constraints

- Do not change files under `boilerplate`.
- Preserve every material rule from the original `AGENTS.md`.
- Keep the root router below 6 KB.
- Keep references useful when the central template is linked from another repository.

## Review Focus

- The root file still communicates the opinionated default stack.
- Every moved rule has one discoverable owner.
- External projects can resolve the referenced documents.
- Validation guidance reduces repeated full checks without weakening completion criteria.
- Codex workflow guidance stays host-aware without changing global configuration.

---

### Task 1: Compact central router

- [x] Replace the long root document with a compact router.
- [x] Move detailed rules to focused references without changing defaults.

### Task 2: Add token-efficient workflow

- [x] Document chat boundaries, context supply, bounded output, batching, and routing.
- [x] Add a reusable milestone checkpoint.

### Task 3: Verify the documentation refactor

- [x] Check formatting, links, root size, rule coverage, and `git diff --check`.
- [x] Confirm `boilerplate` remains unchanged.
