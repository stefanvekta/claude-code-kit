---
description: Run tests. If pattern given, filter; if no tests for changed code, write them.
argument-hint: [optional file or pattern]
allowed-tools: Bash(npm test:*), Bash(npm run test:*), Bash(npx vitest:*), Bash(npx turbo test:*), Bash(make test:*), Read, Edit, Write, Grep, Glob
---

Run the Vitest suite, optionally filtered.

- No `$ARGUMENTS`: `npm test` (runs all workspaces via Turbo).
- With a path: `npx vitest run <path>` (respecting workspace — engine or web).

Protocol:

1. Run the command. Capture failures.
2. If failures: analyze root cause per failure (read the test + the production file). Never silence a test by changing the assertion — fix the production code or the test fixture.
3. If no tests exist for files changed on this branch (`!git diff main...HEAD --name-only`), write them before declaring done. Derive tests from the **requirement** (in CLAUDE.md / plan / Spec Kit spec) rather than mirroring the implementation.
4. For a bug fix, write a **failing test first** that reproduces the bug; confirm it fails against the pre-fix code (if possible via `git stash`); apply the fix; confirm green.

Don't mock the thing under test. Don't mock the DB in integration tests — use the local Postgres (`make docker-up`).

Summary at the end: `<N> tests, <M> failed, <K> new tests added`.
