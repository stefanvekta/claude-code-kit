---
description: Senior-engineer review of the current diff. Read-only.
allowed-tools: Read, Grep, Glob, Bash(git diff:*), Bash(git log:*)
---

Review `!git diff main...HEAD` as a principal engineer on a late-stage codebase would.

Flag, for each finding, **file:line**, **severity** (critical / high / medium / low / nit), and the **minimal fix**:

- Security — auth bypass, injection, secrets, CORS, CSRF, missing authorization, unsafe deserialization, open redirects.
- Data-loss risks — destructive migrations, cascading deletes, race conditions in ingest idempotency.
- Performance — N+1 queries (`.findUnique` inside a loop), missing indexes on FK/WHERE/ORDER BY, unbounded `limit`, sync work on hot paths.
- Correctness — missing error handling, swallowed promises, off-by-one in pagination, JSONB typing gaps (`spendEventIds` pattern), unhandled Zod `.refine()` errors.
- Tests — new behavior without tests; tests asserting implementation rather than requirement.
- Accessibility — UI regressions (heading order, alt text, labels, focus, contrast ≥4.5:1, keyboard reachable).
- Scope creep — changes unrelated to the commit message / PR description.
- Yield-specific — any change under `packages/engine/src/{attribution,controller,encyclopedia}/**` MUST have corresponding `SpendDecision` audit field coverage and test updates. Any change to `packages/web/src/lib/credits/**` needs a CPV-on-every-screen check.

**Do not modify any files.** Read-only.

End with a one-line summary: GO / REVISE / BLOCK and why.
