---
description: Pre-deploy / pre-merge checklist. Report GO or NO-GO.
allowed-tools: Bash(make quality:*), Bash(make test:*), Bash(make docs-check:*), Bash(npm test:*), Bash(npx turbo:*), Bash(git diff:*), Bash(git status:*), Bash(gh pr checks:*), Read, Grep, Glob
---

Pre-deploy / pre-merge checklist for the current branch. Run through every item and report **GO** or **NO-GO** with reasons.

1. **Clean tree** — `!git status` shows no unintended uncommitted files.
2. **Branch is not main** — `!git rev-parse --abbrev-ref HEAD`. Stop if on main.
3. **Quality gate** — `!make quality` (typecheck + lint + format:check). Must pass.
4. **Tests** — `!npm test` (runs Turbo across workspaces). Must pass.
5. **Docs** — if the diff touches API routes, Zod schemas, or DB schema, run `!make docs-check`. CI enforces this.
6. **Secret scan** — `!git diff main...HEAD | grep -ciE '(sk-ant-|sk-[a-zA-Z0-9]{40}|AKIA|ghp_|xox[bprs]-|-----BEGIN (RSA |EC )?PRIVATE KEY-----)'`. Expected count: 0.
7. **E2E** — if the diff touches `packages/web/src/app/**` or `packages/web/src/components/**`, run `!npm run test:e2e` locally.
8. **Visual validator** (Phase 3, if installed) — invoke `/validate-visual` for any UI-touching PR.
9. **Eval suite** (Phase 3, if installed) — if the diff touches `packages/web/src/lib/ai/**` or `onboarding/*.ts`, `!npm run eval` must pass.
10. **Verification auditor** (Phase 2) — every plan item has file:line evidence.
11. **CI checks** (if PR is open) — `!gh pr checks` all green.
12. **Rollback** — a written rollback path exists in the PR description.
13. **Feature flags** — any new risky feature ships flagged off by default.

Report format:

```
GO / NO-GO

Blockers:
- <item>: <reason>

Warnings (non-blocking):
- …

Next step:
- open PR / request review / fix blocker / merge
```
