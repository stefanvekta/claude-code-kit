---
description: Install / re-install the Promptfoo eval loop. No-op if already installed.
allowed-tools: Read, Write, Edit, Bash(npm install:*), Bash(npm ls:*), Bash(mkdir -p:*)
---

Install or repair the Promptfoo eval suite.

Protocol:

1. Check if Promptfoo is already installed: `!npm ls promptfoo --depth=0`. If present, report "evals already installed" and stop unless the user passed `--force`.
2. Install: `npm install -D promptfoo` at repo root.
3. Ensure `evals/` exists with `config.yaml`, `fixtures/`, `scorers/`, `run.sh`. Create any missing.
4. Add `"eval": "promptfoo eval -c evals/config.yaml --output evals/results/$(date -u +%Y%m%d-%H%M%S).jsonl"` to root `package.json` `scripts` if missing.
5. Verify with `!npm run eval -- --help` (should print Promptfoo help text).
6. Report: "evals installed / ready".

Phase 3D of the kit installed this already — this command is the re-install path if the user wipes `node_modules` or the suite drifts.
