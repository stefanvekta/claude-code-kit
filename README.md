# Claude Code kit

A drop-in scaffold that makes a Claude Code session behave like a disciplined senior engineer: plans before coding, blocks destructive commands, verifies every plan item has evidence before opening a PR, runs a fresh-context reviewer on the diff, and keeps sessions healthy across long-running work.

Built for solo operators and small teams who ship real production apps with Claude Code. The goal: make senior-engineer judgment automatic through hooks (100% deterministic), slash commands (workflows), subagents (specialists), and settings (permissions).

## Quick start

```bash
# 1. Clone this kit next to your projects
git clone https://github.com/stefanvekta/claude-code-kit ~/claude-code-kit

# 2. Install the user-level defaults once per machine
~/claude-code-kit/setup.sh --user-level

# 3. In any project you work on, install the project-level kit
cd ~/code/my-project
~/claude-code-kit/setup.sh

# 4. Open Claude Code — /help shows 21 new commands, /agents shows 14 new subagents
```

`setup.sh` is idempotent. Re-run anytime to sync; pass `--force` to overwrite existing files (timestamped backups are made first).

## What you get

- **21 slash commands** under `.claude/commands/` — `/plan`, `/sharpen`, `/commit`, `/pr`, `/review`, `/security-review`, `/a11y-audit`, `/test`, `/debug`, `/explain`, `/refactor`, `/adr`, `/changelog`, `/onboard`, `/checkpoint`, `/verify-plan`, `/validate-visual`, `/eval-review`, `/install-evals`, `/deps-update`, `/ship-it`.
- **14 subagents** under `.claude/agents/` — specialists for code review, security review, test writing, debugging, DB migrations, docs, a11y audits, performance analysis, PR descriptions, dependency auditing, prompt auditing, plan verification, supervision, and visual validation.
- **6 deterministic hooks** under `.claude/hooks/` — block secrets in writes, block `rm -rf /` and similar, block direct writes to `main`, block `pnpm`/`yarn` (npm-first), block known footguns (JSONB pitfall, `'use cache'` + dynamic APIs), format on save, session-start reminders, context-percentage warnings.
- **Permission matrix** in `.claude/settings.json` — allow-list for safe ops, deny-list for destructive, ask-list for moderate.
- **Kit discipline rules** imported into every session's `CLAUDE.md` via `.claude/rules/kit-discipline.md`.
- **Canonical gate stack** — `/sharpen` → `/plan` → `supervisor` → `/verify-plan` → `/review` → `/ship-it` → `/pr`.
- **Eval loop scaffold** at `evals/` — Promptfoo-based regression net for LLM call sites.
- **Semgrep rules** at `.semgrep.yml` — Next.js `'use cache'` safety, JSONB-uuid-any anti-pattern.
- **Playwright MCP registration** at `.mcp.json` — visual validation of UI flows.
- **CI workflow template** — `.github/workflows/model-release-watch.yml` (in docs) pokes a Routine webhook on a cron.
- **Canonical kit mirror** at `~/.claude-kit/` — keep it up to date for easy reinstall.

## Who this is for

Solo operators, founders-with-a-keyboard, small teams, finance/ops people who ship real code with Claude Code and want senior-engineer guardrails in place by default. Not for teams who already have strong SRE/platform tooling wrapped around their repo — the kit would overlap.

If you can read TypeScript but don't reflexively think about SQL injection, backup-first migrations, or how a hook fails open, this kit removes the whole class of mistakes where that intuition would have saved you.

## Reading order

- **[CHEATSHEET.md](CHEATSHEET.md)** — one-page, session / daily / weekly / monthly rhythm. Start here.
- **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** — how it all works, why it's shaped this way, how to extend.
- **[OPERATING_MANUAL.md](OPERATING_MANUAL.md)** — template that ships into each target project. Long-form operating guide.
- **[MODEL_NOTES.md](MODEL_NOTES.md)** — model-tier knobs (Opus vs Sonnet vs Haiku). Imported by project `CLAUDE.md`.

## Customizing

Every command and subagent is a plain-text `.md` file under `.claude/`. Edit in place to match your project's conventions. Commit the edits. Your copy of the kit is yours.

Some files ship with examples from the project this kit was born in (a credit-accounting platform called Yield). You'll see references to "CPV", "patent-critical", "Spotify demo", "engine package", etc. Skim past or delete them. The **generic protocol** is the valuable part — the examples illustrate what it looks like in practice.

To tailor to your project:

1. **`.claude/rules/stack.md`** — create this. Exact commands for install / dev / test / lint / build / deploy. No guessing by Claude Code — use your strings.
2. **`.claude/rules/project-conventions.md`** — create this. Your project's non-obvious rules (DB quirks, API patterns, UI conventions, hot code paths).
3. **Import both into `CLAUDE.md`** — add `@.claude/rules/stack.md` and `@.claude/rules/project-conventions.md` at the top alongside the kit-discipline import.
4. **Project-specific hooks** — add your own `.claude/hooks/*.sh` scripts for deterministic checks (e.g. "forbid writes to migration files older than last release").
5. **Project-specific agents** — add your own `.claude/agents/*.md` for specialists the kit doesn't cover (e.g. `terraform-planner`, `iac-reviewer`).

## Cost envelope

Rough monthly envelope for a solo operator using this kit actively:

| Surface | Monthly |
|---|---|
| Active Claude Code usage | $30–150 |
| Weekly `sync-kit` Routine (optional) | $8–20 |
| Weekly `eval-review` Routine (optional, LLM projects) | $5–30 |
| CI eval job (~100 PRs, LLM projects) | $5–20 |

Optimizations: prompt caching on stable ≥1024-token system prompts, Batch API for non-urgent work (50% off), Haiku for high-volume classification, per-user daily $ cap in production.

## Philosophy

1. **Split the doing from the grading.** No agent that produced output grades its own output. Writer/Reviewer always. Verification in fresh context.
2. **Specs are contracts.** Every plan step ties to a verifiable criterion. "Done" means `verification-auditor` cites file:line evidence for every plan item.
3. **Session health is non-negotiable.** Context above 70%, three wrong answers in a row, or two hours elapsed all trigger a checkpoint. The best session is the one that ends before it degrades.
4. **Hooks are 100%, CLAUDE.md is ~80%.** Safety-critical rules live in hooks and deny-list permissions. Taste and workflow live in CLAUDE.md.
5. **Destructive by-default-ask, irreversible by-default-deny.** `git push --force`, `rm -rf /`, `drizzle-kit push`, `npm publish` — blocked at the hook layer. `git push`, `npm install`, `gh pr merge` — prompted for confirmation.

## License

MIT. See [LICENSE](LICENSE).
