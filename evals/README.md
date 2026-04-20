# Eval suite

Promptfoo-based regression suite for every LLM call site in your project.

## Run

```bash
npm run eval
```

- Uses `ANTHROPIC_API_KEY` from the environment. Without it, promptfoo validates the config (no real calls, exit 0).
- Writes one trace file per run under `evals/results/<YYYYMMDD-HHMMSS>.jsonl` (git-ignored).
- Seeded with one generic `summary` call site so the suite runs out of the box. Replace with your own as you add call sites.

## Layout

```
evals/
  config.yaml                  # providers, prompts, tests — the suite definition
  run.sh                       # npm-script entry point
  prompts/                     # prompt templates (one file per call site)
    summary.txt                # example
  fixtures/                    # YAML cases grouped by call site
    example/
      basic.yaml               # example
    regressions/               # regressions captured by /eval-review
  scorers/                     # custom assertion functions (llm-rubric / javascript)
  results/                     # trace output (gitignored)
```

## Add a case

1. Create `evals/fixtures/<call-site>/<slug>.yaml`:

```yaml
description: <what this case checks>
vars:
  input_text: |
    <whatever the prompt template expects>
assert:
  - type: contains
    value: <required substring>
  - type: icontains
    value: <required substring, case-insensitive>
  - type: javascript
    value: output.length < 600
```

2. Ensure the matching entry exists in `tests:` in `config.yaml`.

3. Run `npm run eval` — new case appears in `evals/results/latest.jsonl`.

## Add a call site

1. Add a prompt template at `evals/prompts/<call-site>.txt` referencing vars with `{{ var_name }}`.
2. Add a `prompts:` entry and a `tests:` entry in `config.yaml` (one per call site; fixture files specify their own `vars` and assertions).
3. Add at least three fixtures under `evals/fixtures/<call-site>/` (happy path, edge, and one adversarial).
4. Wire CI's `eval` job to run when the call site's file changes.

## Scorers

Prefer `contains` / `icontains` for cheap assertions. Use `llm-rubric` sparingly — it costs an extra Claude call per assertion. Document the rubric in plain English so future-you understands what you asked for.

## Rules of the road

- No LLM prompt or model change ships without the eval suite passing. Enforced by `.claude/rules/kit-discipline.md`.
- Sonnet 4.6 is the default provider; add Opus only if the call site legitimately needs it (tradeoff: cost, latency).
- Regressions captured by `/eval-review` land in `evals/fixtures/regressions/` — don't hand-edit, let the command and the Friday Routine manage that directory.
