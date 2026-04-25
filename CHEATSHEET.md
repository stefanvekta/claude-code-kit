# Cheat sheet

One-page reference. Keep this open.

## One feature (session rhythm)

```
/sharpen "<rough ask>"
  ↓ (score ≥8/10 unlocks planning)
/plan
  ↓ (approve plan, exit plan mode)
supervisor      ← invoke for anything bigger than a single-file change
  ↓
/verify-plan    ← every plan item must have file:line evidence
  ↓ (GO)
/review
  ↓
/security-review  (if auth / data / LLM / hot paths)
  ↓
/a11y-audit + /validate-visual  (if UI)
  ↓
/ship-it        ← full pre-deploy checklist
  ↓ (GO)
/pr             ← opens draft, verification-auditor runs again
```

Skip steps that don't apply. A typo fix skips `/sharpen` and `supervisor`. A two-page feature touches every step.

## Daily

| When | Command | Why |
|---|---|---|
| Morning | `/onboard` | Catch up on branch, open work, overnight PRs |
| Before switching tasks | `/checkpoint` | Dump state to `HANDOFF.md` so tomorrow's `/onboard` starts warm |
| Context > 70% (status red) | `/checkpoint` then `/clear` | Context rot makes answers worse, not better |
| After 3 wrong answers on same thing | `/clear` and restart | Sycophancy or stale context — fresh plan beats another reroll |
| End of day mid-feature | `/checkpoint` | Tomorrow-you needs what today-you learned |

## Weekly

| When | Action | Why |
|---|---|---|
| Sunday 21:00 | `sync-kit` Routine fires (if set up at claude.ai/code/routines) | Researches Claude Code / OWASP / your stacks / model releases; opens a PR with proposed kit updates |
| Friday 17:00 | `eval-review` Routine fires (LLM projects) | Pulls worst 50 traces from the week, converts each into a regression fixture, opens a PR |
| Monday AM | Review both PRs | Accept, reject, comment per change |
| Any day | `/deps-update` | Dependency sweep with slopsquatting defense |

## Monthly

| When | Action | Why |
|---|---|---|
| First business day | Re-read `CLAUDE.md`, `.claude/rules/`, `MODEL_NOTES.md` | Add new Known Pitfalls that bit you |
| First business day | Delete commands/agents you never ran | Kit cruft is worse than sparse kit |
| First business day | `~/claude-code-kit/setup.sh --force` (if the kit repo moved ahead) | Refresh to latest kit state |

## The 5 commands you'll actually use

| Command | What it does | When |
|---|---|---|
| `/onboard` | Reads `HANDOFF.md` + `CLAUDE.md` + recent commits, summarizes | Every morning |
| `/plan` | Plan mode, drafts steps, waits for approval | Anything > 10 lines |
| `/review` | Senior-engineer review of diff, read-only | Before every PR |
| `/security-review` | OWASP Top 10 + LLM Top 10 | After auth / data / LLM changes |
| `/ship-it` | Pre-deploy checklist: quality, tests, docs, secret scan | Before merging |

## The 5 agents that carry the kit

| Agent | Job |
|---|---|
| `supervisor` | Orchestrator. Spawns up to 4 specialists in parallel, synthesizes. Invoke for multi-file work. |
| `verification-auditor` | Fresh context. Reads plan + diff, returns PASS with file:line or FAIL per item. Runs inside `/pr`. |
| `security-reviewer` | OWASP + LLM Top 10 on the diff. Opus. Hard-fails on secrets in code, raw SQL, missing authz. |
| `prompt-auditor` | Scores a rough ask on 8 dimensions. Below 8/10 → answer questions before `/plan`. Invoked by `/sharpen`. |
| `code-reviewer` | Principal-engineer review. Naming, dead code, missing tests, scope creep. |

## The hooks that keep you safe

All fire 100% of the time. No way to bypass short of editing the scripts.

| Hook | What it blocks |
|---|---|
| `block-secrets.sh` | Writes to `.env*`; inline `sk-*`, `AKIA*`, `ghp_*`, private keys |
| `protect-bash.sh` | `rm -rf /`, forkbombs, `dd if=`, `mkfs.*`, `chmod 777 /`; `git commit` while HEAD is on `main`/`master`; `git push` to main; `git push --force`; `git reset --hard`; `drizzle-kit push`; `supabase db reset`; `prisma db push`; `--accept-data-loss`; `npm publish`; `--no-verify`; `pnpm` / `yarn` (npm-first) |
| `forbid-dangerous-patterns.sh` | `= ANY(...::uuid[])` on JSONB columns; `'use cache'` + `cookies()` / `headers()` in the same file |
| `format-on-save.sh` | Nothing. Runs prettier on every ts/tsx/json/md/css/yml write. Non-blocking. |
| `session-start-banner.sh` | Nothing. Injects house rules at session start. |
| `context-warn.sh` | Nothing. Prompts `/checkpoint` when system signals context pressure. |

## Thinking budget keywords

Sprinkle into your prompt when a problem needs more deliberation:

| Keyword | Budget |
|---|---|
| `think` | ~4K tokens |
| `think hard` | ~10K |
| `think harder` | ~24K |
| `ultrathink` | ~32K |

Default model is Sonnet. Escalate to Opus via `/model opus` for planning on load-bearing changes or hard debugging.

## Status line decoder

The bar shows `<model> ⎇ <branch> ctx <%> · $<cost>`. Color:

- **Green** context `< 50%` — keep going
- **Yellow** `50–70%` — consider `/checkpoint` before the next big step
- **Red** `> 70%` — `/checkpoint` now, then `/clear`

## If something feels off

- A hook blocked you — read the stderr. It tells you exactly what and why. If the block is wrong, edit `.claude/hooks/<name>.sh`.
- Claude went sideways — `Esc` interrupts without losing context. `Esc Esc` opens the checkpoint menu.
- You pushed to main by accident — you shouldn't be able to (hook blocks it). If you force past: `git revert`, not `git reset --hard`. Tell the team.
- A subagent ran forever — `Esc`. Then `/clear` if context got polluted.

## Extending the kit

1. **New command** — drop `.claude/commands/<name>.md` with YAML frontmatter (`description:`, optional `allowed-tools:`, `argument-hint:`).
2. **New subagent** — drop `.claude/agents/<name>.md` with `name:`, `description:`, `tools:`, `model:` in frontmatter.
3. **New hook** — drop `.claude/hooks/<name>.sh`, `chmod +x`, wire in `.claude/settings.json` under the appropriate event.
4. **New rule** — drop `.claude/rules/<name>.md`, import from `CLAUDE.md` via `@.claude/rules/<name>.md`.

Commit each addition separately with `feat(kit): ...`.
