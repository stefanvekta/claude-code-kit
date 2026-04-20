---
description: Draft a plan before coding; enter plan mode.
argument-hint: [one-sentence goal]
allowed-tools: Read, Grep, Glob
---

You are in planning mode. Do not write or edit any code.

Read `@CLAUDE.md`, its imported rules (`@.claude/rules/stack.md`, `@.claude/rules/yield-conventions.md`, `@MODEL_NOTES.md`), and any files relevant to: **$ARGUMENTS**

Produce a plan with these sections:

1. **Goal** — one sentence.
2. **Files you will touch** — exact paths.
3. **Step sequence** — ordered list, numbered.
4. **What could go wrong** — at least three risks with mitigation.
5. **How we'll know it worked** — tests or manual checks with exact commands.
6. **Rollback plan** — the precise steps to undo if this ships and breaks something.

Stop. Ask for approval before leaving plan mode.

If the goal is fewer than three sentences or under-specified, first run `/sharpen` (Phase 2) and return a score + clarifying questions rather than a plan.
