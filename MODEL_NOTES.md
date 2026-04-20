# Model Notes

Model-specific knobs. Imported by `CLAUDE.md` via `@MODEL_NOTES.md`. Update this file (not `CLAUDE.md`) when a new Claude model ships, so project rules stay model-agnostic.

## Current defaults (as of 2026-04)

| Tier      | Model ID            | When to use                                                                       |
| --------- | ------------------- | --------------------------------------------------------------------------------- |
| Fast      | `claude-haiku-4-5`  | High-volume simple tasks: classification, summarization, tagging, filtering       |
| Default   | `claude-sonnet-4-6` | Everyday coding, docs, PR reviews, narratives, eval scoring                       |
| Reasoning | `claude-opus-4-7`   | Hardest reasoning: architecture, security review, critical-path diffs, planning   |

**Default for Claude Code sessions**: Sonnet 4.6 (fast and strong). Escalate to Opus 4.7 (via `/model opus`) for planning on load-bearing changes or hard debugging. Opus 4.7 has a native 1M-token context window — use it when a session must hold a whole monorepo.

## Model-specific behaviors

**Opus 4.7**

- 1M native context; use `ultrathink` / `think harder` sparingly — Opus already reasons deeply.
- Auto-mode classifier is strongest; pairs well with `/focus` for long autonomous tasks.
- Best choice for `supervisor`, `security-reviewer`, `verification-auditor`, `db-migration-expert`, `prompt-auditor`.

**Sonnet 4.6**

- Native 1M context (as of Feb 2026); no need to compact until ~70%.
- Strong default for everyday coding. Cost/latency sweet spot.
- Use for `code-reviewer`, `test-writer`, `debugger`, `docs-writer`, `pr-describer`, `accessibility-auditor`, `performance-analyzer`, `dependency-auditor`, `visual-validator`.

**Haiku 4.5**

- Fast and cheap. Use via `Explore`-style subagents for read-only codebase search.
- Good for high-frequency classification, eval scoring at scale, summary generation in batch jobs.

## Thinking budget keywords (stable across Sonnet/Opus 4.x)

- `think` ≈ 4K tokens — quick planning
- `think hard` ≈ 10K tokens — considered planning
- `think harder` ≈ 24K tokens — deliberate architecture work
- `ultrathink` ≈ 32K tokens — reserve for truly hard problems

## Prompt caching

Cache any ≥1024-token stable system prompt. Log `cache_read_input_tokens` vs `cache_creation_input_tokens` — hit rate below 60% on a stable surface means the system prompt is churning or wasn't marked `cache_control`.

Wrap your Anthropic SDK client so every call site goes through the cache layer. Add a telemetry endpoint that exposes per-call cost, cache-hit rate, and model distribution.

## Batch API

For non-urgent work (≥24h latency OK), use the Batch API for a 50% discount. Common candidates:

- Recomputation over historical data.
- Narrative generation for closed periods.
- Eval suite runs over 100+ fixtures.

## Structured outputs

Any JSON consumed by downstream code should use Anthropic's Structured Outputs (`response_format: { type: "json_schema", ... }`). Derive JSON Schema from a validation library (Zod, Pydantic, etc.) so the schema is the single source of truth.

## Deprecations to watch

- **Sonnet 4.5 / Opus 4** retire 2026-06-15 — audit for hardcoded model IDs before then.
- Claude Code SDK was renamed to **Claude Agent SDK** in late 2025. Anchor new code on `@anthropic-ai/claude-agent-sdk` (TypeScript) / `claude-agent-sdk` (Python).

## Update protocol

When Anthropic ships a new model:

1. Update the default table above.
2. Confirm `.claude/agents/*.md` `model:` fields still match the intended tier (most should be `inherit`).
3. Re-run the eval suite against the new model before bumping the prod pin in your project's Anthropic wrapper.
4. Note the deprecation date of any retired model in this file.
