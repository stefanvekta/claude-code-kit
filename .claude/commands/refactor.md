---
description: Refactor without changing behavior. Tests must be green first.
argument-hint: [scope or file]
allowed-tools: Read, Edit, MultiEdit, Grep, Glob, Bash(npm test:*), Bash(npx vitest:*), Bash(make quality:*)
---

Refactor **$ARGUMENTS** without changing behavior.

Pre-flight:

1. Confirm the current test suite is **green** (`npm test`). Stop if it isn't — fix or surface the failure first.
2. If there are no tests for the target, write characterization tests first (`/test`). Do not refactor untested code blind.

Then:

1. Print a plan: what you'll change, why, what stays identical. Wait for user confirmation.
2. Apply in **small, reversible steps**. Run tests after each step.
3. One refactor per commit. Conventional: `refactor(scope): …`.
4. Never mix refactor + feature in a single change. If the diff starts adding behavior, split it.

Yield-specific:

- Engine package: maintain purity (no web/DB imports) and `.js` extensions on relative imports.
- `packages/web/src/lib/credits/**` refactors require running the Spotify seed + visual check of `/dashboard` before merge.
- Patent-critical modules (`attribution`, `controller`, `encyclopedia`): refactors require `security-reviewer` + updated `PATENT_CLAIM_EVIDENCE.md` if any claim-cited line moves.
