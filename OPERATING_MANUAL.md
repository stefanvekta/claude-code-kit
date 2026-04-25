# Operating Manual

Plain-English, day-to-day guide for running the Claude Code kit on a project. Ships alongside `MODEL_NOTES.md` into every project `setup.sh` installs.

> **Scope.** This manual is about the _kit_ (slash commands, subagents, hooks). Your project's architecture, domain model, and product decisions live in `CLAUDE.md` and whatever docs you maintain alongside it. Keep the two mental models separate.

---

## Quick start (the five commands you'll use most)

| Command            | What it does                                                          | When to reach for it                                         |
| ------------------ | --------------------------------------------------------------------- | ------------------------------------------------------------ |
| `/onboard`         | Reads `HANDOFF.md` (if any), `CLAUDE.md`, last 20 commits; summarizes | Every morning or after a break                               |
| `/plan`            | Enters plan mode, drafts a plan, waits for your approval              | Any change >10 lines or touching auth/DB/payments/migrations |
| `/review`          | Senior-engineer review of the current diff, read-only                 | Before opening a PR                                          |
| `/security-review` | OWASP Top 10 2025 + LLM Top 10 check on recent changes                | After any auth/data/LLM-tool change                          |
| `/ship-it`         | Full pre-deploy checklist (quality, tests, docs, secret scan)         | Before merging                                               |

Full command list: `/help`. Subagent list: `/agents`.

---

## What's in this kit

- **21 slash commands** under `.claude/commands/` — the five above plus `/commit`, `/pr`, `/a11y-audit`, `/test`, `/debug`, `/explain`, `/refactor`, `/adr`, `/changelog`, `/deps-update`, `/sharpen`, `/checkpoint`, `/verify-plan`, `/validate-visual`, `/eval-review`, `/install-evals`.
- **14 subagents** under `.claude/agents/` — `security-reviewer`, `code-reviewer`, `test-writer`, `debugger`, `db-migration-expert`, `docs-writer`, `accessibility-auditor`, `performance-analyzer`, `pr-describer`, `dependency-auditor`, `prompt-auditor`, `verification-auditor`, `supervisor`, `visual-validator`.
- **6 hooks** under `.claude/hooks/` that fire deterministically:
  - `block-secrets.sh` — blocks writes to `.env*` and inline secret patterns.
  - `protect-bash.sh` — blocks `rm -rf /`, `git push --force`, `git commit` while on main/master, `git push` to main/master, `git reset --hard`, destructive DB ops (`drizzle-kit push`, `supabase db reset`, `prisma db push`, `--accept-data-loss`), `pnpm`/`yarn` (npm-first), `npm publish`, `--no-verify`.
  - `forbid-dangerous-patterns.sh` — blocks known footguns at write time (JSONB `= ANY(...::uuid[])`, `'use cache'` + `cookies()`/`headers()`).
  - `format-on-save.sh` — runs prettier on ts/tsx/json/md/css after each write.
  - `session-start-banner.sh` — prints house rules at session start.
  - `context-warn.sh` — nudges toward `/checkpoint` when context pressure rises.
  - Also wired: `status-line.sh` as the Claude Code status-bar command (not under the `hooks:` config).
- **Permission matrix** in `.claude/settings.json` — allow-list for common ops, deny-list for destructive, ask-list for moderate-risk.
- **Kit discipline rules** at `.claude/rules/kit-discipline.md`, imported into `CLAUDE.md`.

---

## The safety story in one paragraph

Hooks fire 100% of the time. `CLAUDE.md` is advisory (roughly 80% adherence). So destructive operations, secret handling, and writes to main all live in the hooks + deny-list — the model cannot bypass them. Everything else (taste, workflow, style) lives in `CLAUDE.md` + rules. You can still override the hooks by editing them; they're in the repo and versioned with the code.

---

## Rhythm

How the kit fits into the week. Defaults — adjust after a few cycles.

### One feature (session rhythm)

The canonical flow for anything non-trivial:

```
/sharpen "<rough ask>"
  ↓ (score ≥8/10 unlocks planning)
/plan          ← or /speckit.specify if Spec Kit installed
  ↓ (approve plan, exit plan mode)
supervisor     ← implicit: "any feature larger than a single-file change"
  ↓ (specialists run in parallel: test-writer, code-reviewer, security-reviewer, …)
/verify-plan   ← every plan item must have file:line evidence
  ↓ (GO verdict)
/review
  ↓
/security-review    (if auth / data / LLM / security-critical)
  ↓
/a11y-audit + /validate-visual   (if UI)
  ↓
/ship-it       ← full pre-deploy checklist
  ↓ (GO)
/pr            ← invokes pr-describer + verification-auditor again before opening
```

Not every step fires for every change. A one-line bug fix skips `supervisor`. A doc typo might skip `/plan`. A two-page feature touches every step — the gate stack is what makes small teams ship like larger ones.

### Daily

- **Morning**: `/onboard` catches you up on whatever branch you left open and what's on disk vs committed. Read any overnight Routine PRs before starting new work.
- **During the day**: run `/checkpoint` before switching tasks. If context crosses 70% (status-line turns red), `/checkpoint` then `/clear`.
- **End of day**: one final `/checkpoint` if you're mid-feature, so tomorrow's `/onboard` has something to read.

### Weekly

- **Sunday 21:00** (local, if set up): `sync-kit` Routine fires. Research pass across Claude Code / OWASP / your stacks / model releases / LLM best practices; opens a PR with proposed updates.
- **Monday morning**: review the `sync-kit` PR. Accept, reject, or comment per change. Also review the Friday `eval-review` PR if it generated regressions.
- **Friday 17:00** (local, if set up): `eval-review` Routine fires. Pulls the 50 worst traces from `evals/results/` over the past 7 days, converts each into a regression fixture, opens a PR.
- **Any day**: `/deps-update` when you have 15 minutes for a dependency sweep.

### Monthly

- **First business day**: deeper kit review. Re-read `CLAUDE.md`, `.claude/rules/`, `MODEL_NOTES.md`. Add Known Pitfalls that bit you in the last month. Delete commands/agents you never ran.
- **Refresh the kit**: run `~/claude-code-kit/setup.sh --force` from your project root (after pulling the latest in the kit repo) so your project picks up the latest hooks, rules, and agents.

---

## Feature deep-dives

### /sharpen — the prompt-quality gate

- **What it does.** Scores a rough task ask on 8 dimensions (goal, user, success, non-goals, constraints, failure modes, data shape, a11y). Returns a rewritten ask + clarifying questions. ≥8/10 unlocks `/plan`.
- **When to use.** Any task described in fewer than three sentences. Also: any task where you're not sure what "done" looks like.
- **Why it matters.** Vague asks → wandering sessions. A `prompt-auditor` score exposes the vagueness before it costs you an hour.
- **What low scores mean.** 5–7: answer the 2–3 clarifying questions, re-run `/sharpen`. Below 5: the ask isn't a task yet — answer the questions first, don't even try to rewrite.

### /checkpoint and the 70% rule

- **What it does.** Dumps the session state (goal, done/pending, on disk vs committed, what to read next, open questions, notes) to `HANDOFF.md` at repo root. Suggests `/clear`.
- **When to use.**
  - Context crosses 70% (status-line red).
  - You're switching to a different task.
  - End of day on a multi-session feature.
  - Claude has been wrong three times in a row on the same thing — that's sycophancy or context rot, not progress. `/checkpoint`, `/clear`, restart with a fresh plan.
- **The three-wrong rule.** If you catch yourself saying "no, again" three times, stop. The problem isn't the next attempt — the accumulated context is misleading the model. Fresh session beats another reroll.

### verification-auditor — the plan-delivery gate

- **What it does.** Read-only, runs in a fresh context (it did not write the code it's auditing). Reads the plan source (TodoWrite state, plan file, Spec Kit spec, or git-log fallback) and, for every plan item, returns PASS with file:line evidence or FAIL.
- **When it runs.** Automatically inside `/pr` before the PR opens. On demand via `/verify-plan`.
- **What PASS / PARTIAL / FAIL mean.** PASS is cited with file:line. PARTIAL means half-shipped; cited evidence + specific gap. FAIL means the item didn't land. Missing items are hard blockers on `/pr`.

### supervisor — the orchestrator

- **What it does.** Reads the plan, decomposes into independent chunks, spawns up to 4 specialists in parallel via the Task tool, synthesizes results, returns one go/no-go decision point. Doesn't write code itself.
- **When to use.** Any feature larger than a single-file change. If you find yourself running multiple specialist subagents by hand, `supervisor` orchestrates them for you.
- **Common patterns.** New feature with UI → test-writer + code-reviewer + accessibility-auditor + visual-validator. DB migration → db-migration-expert + test-writer + security-reviewer. LLM change → code-reviewer + security-reviewer + eval-review follow-up.
- **Hard ceiling.** 4 specialists per invocation. If you want more, split the work — you're missing structure in the plan.

### Spec Kit — spec-driven development (optional)

Install via `uvx --from specify-cli specify init --here --ai claude --force` (requires [`uv`](https://astral.sh/uv)). Installs `.specify/` + `/speckit.*` commands. When installed, the feature flow changes to: `/speckit.specify` → `/speckit.clarify` → `/speckit.plan` → `/speckit.tasks` → `supervisor` → `/verify-plan`. `verification-auditor` then reads `.specify/features/<current>/plan.md` + `tasks.md` as the canonical plan source.

If Spec Kit's upstream release assets are missing for your chosen AI (as seen in April 2026), re-try when a new release lands. Until then, `/plan` is the drafting step.

### Eval loop — the LLM regression net

- **What it does.** Promptfoo suite under `evals/`. Each prompt template + fixture pair becomes a test run; assertions check output shape, content, bounds. Results append to `evals/results/<timestamp>.jsonl`.
- **When it runs.** On every PR (CI job `eval`). Weekly via the `eval-review` Routine (captures failures as regression fixtures).
- **How to grow it.** Add a call site → add `evals/prompts/<site>.txt` + at least 3 fixtures under `evals/fixtures/<site>/`. See `evals/README.md`.
- **Cost.** Varies with fixture count × prompt size × provider. Sonnet 4.6 with ~10 fixtures at 1K tokens each ≈ $0.05–0.20 per run. Validate-only runs (no `ANTHROPIC_API_KEY`) cost nothing.

### visual-validator — the UI regression net

- **What it does.** Walks critical flows in a real browser via Playwright MCP. Screenshots per step into `.claude/visual-baselines/`, checks console + network for errors, diffs against last committed baseline.
- **When it runs.** On demand via `/validate-visual`. Auto-invoked by `/ship-it` for UI-touching diffs.
- **First-use.** Downloads a headless browser (~200 MB) the first time. Keychain prompt on macOS.
- **Baselines.** Committed under `.claude/visual-baselines/<flow>/*.png`. When a design change lands, delete the old baseline and re-run to capture the new.

---

## Cost expectations

Rough envelope for a solo operator using this kit actively:

| Surface                   | Frequency   | Cost per run          | Monthly estimate    |
| ------------------------- | ----------- | --------------------- | ------------------- |
| Active Claude Code usage  | Daily       | $1–10                 | $30–150             |
| `sync-kit` Routine        | Weekly      | $2–5                  | $8–20               |
| `eval-review` Routine     | Weekly      | varies (trace vol)    | $5–30               |
| CI eval job               | Per PR      | $0.05–0.20            | $5–20 (100 PRs/mo)  |
| `visual-validator`        | Per UI PR   | $0 (no LLM cost)      | $0                  |
| `supervisor` orchestrator | Per feature | Opus × 4 specialists  | included in daily   |

Optimizations that actually move the needle:

- **Prompt caching** on any stable ≥1024-token system prompt. Log `cache_read_input_tokens` vs `cache_creation_input_tokens`; below 60% hit rate means the prompt is churning.
- **Batch API** for non-urgent work (50% discount). Candidates: historical recomputation, quarterly narratives, eval fixture regeneration.
- **Haiku** for classification / summarization. Default to Sonnet for coding, Opus only for hardest planning + security review.
- **Per-user daily $ cap** in production code. Enforce at the Anthropic wrapper.

---

## Known Pitfalls guidance

`CLAUDE.md` has a "Pitfalls" section. Treat it as an accumulating ledger, not documentation written in one sitting.

**When to add an entry:**

- You corrected Claude on the same thing twice. Add it (project-specific → project `CLAUDE.md`; cross-project → user-level `~/.claude/CLAUDE.md`).
- You found a non-obvious constraint — a framework quirk, a tooling gotcha, a deployment trap — that cost you more than 15 minutes to figure out.
- A subagent missed something important. Either tighten the subagent's prompt or add the rule to `CLAUDE.md` so the review layer catches it next time.

**Format:**

- One line, imperative. "Do X, not Y." or "Never assume Z."
- Include a `file_path:line` example if it exists.
- No historical context in the pitfall itself. The why goes in the ADR or commit message.

**When to remove an entry:**

- The underlying constraint is gone (framework version bumped, code refactored away the gotcha).
- A hook now enforces it — the pitfall has been promoted to a deterministic check. Delete the `CLAUDE.md` line.
- It hasn't bitten anyone in six months. Prune.

---

## If something goes wrong

- **A hook blocked me and I'm not sure why.** Read the stderr message Claude received — it explains what was blocked and why. If the block is wrong, edit the hook script in `.claude/hooks/`.
- **The format-on-save hook broke my file.** Unlikely (prettier is idempotent), but revert with `git checkout -- <file>`.
- **I pushed to main by accident.** You shouldn't be able to — `git push` is in the `ask` list and pushes to `main` are blocked in the bash guard. If you force your way past: `git revert`, not `git reset --hard`. Tell the team.
- **A subagent took forever.** Press `Esc` to interrupt; `Esc+Esc` opens the checkpoint menu. Start a fresh session with `/clear` if context is polluted.

---

## Routines — the cloud-side rhythm

Routines are scheduled Claude sessions running in Anthropic's cloud. They can't be created from a Claude Code session — set them up at [claude.ai/code/routines](https://claude.ai/code/routines). The kit recommends two:

### 1. `sync-kit` — weekly kit updater

- Schedule: Sundays, 21:00 local time.
- Additional trigger: webhook (copy the URL, save as repo secret `CLAUDE_ROUTINE_WEBHOOK`; the `model-release-watch.yml` workflow pokes it every Monday).
- Prompt (edit `<YOUR_REPO>` and the stack list for your project):

```
Research what's new in Claude Code, OWASP Top 10, my detected stacks
(<YOUR STACK HERE, e.g. Next.js 15, Node 22, Postgres, ...>), Anthropic
model releases, and LLM best practices since the last run. Diff against
CLAUDE.md, .claude/commands/, .claude/agents/, MODEL_NOTES.md at
<YOUR_REPO> (branch: main). If anything meaningful changed, open a PR
with proposed updates and a plain-English "why this matters" line for
each change. Expected cost ~$2–5 per run.
```

### 2. `eval-review` — weekly LLM regression-capture

- Schedule: Fridays, 17:00 local time.
- Prompt:

```
Run /eval-review on <YOUR_REPO> (branch: main). Pull the 50 worst traces
from evals/results/*.jsonl over the past 7 days. For each, add a fixture
to evals/fixtures/regressions/ with assertions that would catch the
regression. Open a single PR: "test(evals): add <N> regressions from
<date range>". Cost varies with trace volume.
```

Once both are created, the weekly rhythm becomes: Sunday night a PR appears proposing kit updates; Friday evening a PR appears adding LLM regression cases. Monday morning, review both.

### Playwright MCP (first-use)

`.mcp.json` registers the Playwright MCP via `npx -y @playwright/mcp@latest`. The first invocation of `/validate-visual` downloads a headless browser (~200 MB Chromium). After that it's cached under `~/.cache/ms-playwright/`. macOS keychain prompt on first run — accept it; Playwright uses the keychain for its local HTTP-server cert.
