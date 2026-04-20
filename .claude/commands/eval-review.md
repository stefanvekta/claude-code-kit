---
description: Convert the worst eval traces from the last week into regression test cases. Opens a PR.
allowed-tools: Read, Write, Edit, Grep, Glob, Bash(npm run eval:*), Bash(git:*), Bash(gh:*)
---

Weekly eval-review pass. Converts failing or low-scoring Promptfoo traces into regression fixtures.

Protocol:

1. Read `evals/results/*.jsonl` (appended by `npm run eval`). If it doesn't exist, report "no traces in the last run" and stop.
2. Score each trace. Anything with a failing assertion, or a score below 0.7, is a candidate.
3. Take the 50 worst candidates across the last 7 days (or all of them if fewer).
4. For each, generate a new fixture file in `evals/fixtures/regressions/YYYY-MM-DD-<slug>.yaml` with:
   - `vars`: the input that produced the bad output
   - `assert`: at least one `contains`, `icontains`, `javascript`, or `llm-rubric` assertion that would catch the regression
5. Add the regressions to `evals/config.yaml` → `tests` array.
6. Run `npm run eval` once to confirm the new fixtures at least parse and execute.
7. Commit as `test(evals): add <N> regressions from <date range>` and open a PR.

This command is the core of the weekly `eval-review` Routine (see `OPERATING_MANUAL.md` for the Anthropic cloud Routine setup).
