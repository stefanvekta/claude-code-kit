---
description: Systematic debugging. Hypothesis-driven, not guess-and-check.
argument-hint: [error or observed behavior]
allowed-tools: Read, Grep, Glob, Bash(git log:*), Bash(git diff:*), Bash(npm test:*), Bash(npx vitest:*), Bash(curl -s http://localhost:*)
---

Debug mode. **Do not write code yet.**

Ask the user (if not already provided in `$ARGUMENTS`):

1. Exact error message or observed behavior (copy-paste, don't paraphrase).
2. Last time it worked.
3. What changed since then (`!git log --oneline -20`).

Then:

1. **Reproduce** with the smallest possible input. If you can't reproduce, stop and say so.
2. **List at least three hypotheses**, ranked by prior probability. Each hypothesis gets:
   - A cheap experiment that would confirm or refute it.
   - What observation would count as confirmation.
3. **Run the cheapest experiment first.** Update beliefs. Iterate.
4. Delegate to the `debugger` subagent for multi-file investigations that would pollute the main context.

Explain in plain English, not jargon. If the bug is in patent-critical territory (`packages/engine/src/{attribution,controller,encyclopedia}/**`), treat `one-vision.test.ts` as a regression canary — make sure it's green before you claim the bug is fixed.
