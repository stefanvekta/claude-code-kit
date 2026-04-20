---
description: Audit the current branch against the plan. Every plan item gets PASS with file:line, or FAIL.
allowed-tools: Read, Grep, Glob, Bash(git diff:*), Bash(git log:*), Bash(git show:*)
---

Delegate to the `verification-auditor` subagent.

Gather the plan input in this priority order:

1. If a plan file path was given in `$ARGUMENTS`, use it.
2. Else if TodoWrite has items for this session, pass them.
3. Else if `.specify/features/<current>/plan.md` exists, use it (Phase 3).
4. Else fall back to `git log main...HEAD --oneline` and treat each subject as a plan item.

The auditor returns a numbered checklist. For every `FAIL` or `PARTIAL`, iterate with the user before opening a PR — don't let the auditor's output get folded into the PR body as silent open items.

If the verdict is `GO`, you can proceed with `/pr`. If `BLOCK`, list the blockers clearly and stop.
