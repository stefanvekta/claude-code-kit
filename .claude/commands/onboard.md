---
description: Catch me up after time away. Read handoff + CLAUDE.md + recent commits.
allowed-tools: Read, Glob, Bash(git status:*), Bash(git log:*), Bash(git branch:*)
---

I'm returning to this project. Catch me up in under 300 words.

Read, in this order:

1. `HANDOFF.md` if it exists — previous session's handoff notes (highest priority).
2. `CLAUDE.md` and its imports (`.claude/rules/stack.md`, `.claude/rules/yield-conventions.md`, `MODEL_NOTES.md`).
3. `README.md` if present.
4. `!git status` — current branch + dirty files.
5. `!git branch --show-current` — current branch.
6. `!git log -20 --oneline` — recent commits across the repo.
7. `!git log main...HEAD --oneline 2>/dev/null` — commits on this branch vs main.
8. `OPERATING_MANUAL.md` section labeled "Phase-by-phase status" — what's installed and what's not.

Summarize:

- What this project is — 1 sentence.
- Where I left off — from HANDOFF.md if any, else from the last commits.
- What's dirty on disk vs committed.
- What's on this branch that main doesn't have.
- What's broken or pending.
- First three things to do next.

End with: "Tell me what you want to tackle, or start with the first-thing-to-do-next."
