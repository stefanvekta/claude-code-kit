---
description: Explain a file, module, or concept in plain English.
argument-hint: [path or concept]
allowed-tools: Read, Grep, Glob, Bash(git log:*)
---

Explain **$ARGUMENTS** to someone who reads code fluently but hasn't seen this system.

Structure:

1. **Analogy first** — one sentence, a concrete metaphor.
2. **Problem it solves** — why this exists at all.
3. **Walk through** — the key file(s) or the key idea, in order.
4. **One gotcha** — the non-obvious thing that bites people.

Skip jargon or define it inline. Under 400 words unless the user asks for more.

If the target is a Yield-specific concept (CPV, Attribution, Spend Controller, Encyclopedia, one of the 11 ingest tiers, a compute route), cite the relevant file in `CLAUDE.md`'s architecture diagram and link to the file with `file:line`. If it's patent-critical, note that `RESTORATION_STATUS.md` and `PATENT_CLAIM_EVIDENCE.md` hold the authoritative mapping.
