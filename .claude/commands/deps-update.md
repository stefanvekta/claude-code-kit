---
description: Update dependencies safely. One package at a time. Never major without approval.
allowed-tools: Bash(npm outdated:*), Bash(npm audit:*), Bash(npm install:*), Bash(npm test:*), Bash(make quality:*), Bash(git:*), Read, Edit, WebFetch
---

Update dependencies safely. Delegate heavy lifting to the `dependency-auditor` subagent.

Protocol:

1. `!npm outdated` — list candidates.
2. `!npm audit --audit-level=high` — surface security upgrades that jump the queue.
3. For each candidate:
   - **Read the changelog** (`npmjs.com/package/<name>` or the repo's CHANGELOG.md). Note breaking changes.
   - Verify the package still has real download volume — **slopsquatting defense**. `dependency-auditor` runs this check.
   - Prefer **patch** > **minor** > **major**. Majors require the user's approval with the changelog summary in front of them.
4. Update **one package at a time**:
   - `npm install <pkg>@<version> --workspace=<ws>` (or root).
   - `make quality && npm test`.
   - Commit separately: `chore(deps): bump <pkg> from <old> to <new>`.
5. If tests fail after an update, revert the update (`git checkout -- package.json package-lock.json`) and report the incompatibility — do not try to patch around a broken upgrade.

**Never** run `npm update` blindly (it can leapfrog majors). **Never** touch `@yield/sdk` or core engine deps without a plan.
