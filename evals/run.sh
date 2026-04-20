#!/usr/bin/env bash
# Thin wrapper: `npm run eval` calls this. Writes a timestamped trace file
# alongside ./evals/results/latest.jsonl so /eval-review has history.

set -eu

cd "$(dirname "$0")/.."

mkdir -p evals/results

if [ -z "${ANTHROPIC_API_KEY:-}" ]; then
  echo "ANTHROPIC_API_KEY not set. Validating config without executing."
  exec npx promptfoo validate -c evals/config.yaml
fi

ts="$(date -u +%Y%m%d-%H%M%S)"
exec npx promptfoo eval -c evals/config.yaml --output "evals/results/${ts}.jsonl"
