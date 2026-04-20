---
description: Score a rough task ask on 8 dimensions. Return a rewritten ask + gaps. ≥8/10 unlocks /plan.
argument-hint: [rough task description]
allowed-tools: Read, Grep, Glob
---

The user's ask: **$ARGUMENTS**

Delegate to the `prompt-auditor` subagent. Its job is to score the ask on eight dimensions, rewrite it sharper, and surface gaps as clarifying questions.

Rules for interpreting the result:

- **Score ≥ 8/10** → the ask is ready. Offer `/plan` (or `/speckit.specify` in Phase 3) next.
- **Score 5–7** → rewritten ask + up to three clarifying questions. Wait for answers before planning.
- **Score < 5** → ask is too vague. Return only the clarifying questions; don't attempt a rewrite yet.

Do **not** write code. Do **not** enter plan mode yet. The point of this command is to catch "fix the bug" or "make it better" before they become a 30-minute wandering session.

If `$ARGUMENTS` is empty, prompt the user for the ask first.
