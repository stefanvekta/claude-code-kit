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

The auditor returns:

1. **Plan items** — a numbered checklist with PASS / FAIL / PARTIAL + `file:line` citations.
2. **Risk retrospective** (only if the plan had a "What could go wrong" / "Risks" / "Failure modes" section) — for each risk, materialization (YES / PARTIAL / NO / UNKNOWN) + evidence + mitigation status + one-sentence lesson; plus any *new* risks that surfaced during the build.
3. **Proposed Pitfalls additions** — 0–3 imperative one-liners the user can optionally paste into project `CLAUDE.md`. The auditor never edits `CLAUDE.md` itself.

For every `FAIL` or `PARTIAL`, iterate with the user before opening a PR — don't let the auditor's output get folded into the PR body as silent open items.

For any risk that came back `YES` without a `triggered` mitigation, treat it as a blocker equivalent — either the mitigation needs to happen retroactively (test, hook, rollback plan) or the plan needs an ADR explaining why the risk is now accepted.

If the verdict is `GO`, you can proceed with `/pr`. If `BLOCK`, list the blockers clearly and stop.
