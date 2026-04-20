# Architecture

How this kit works, why it's shaped this way, and how to extend it.

## Why this exists

Claude Code is intentionally low-level. It ships with a powerful configuration surface (memory files, hooks, subagents, commands, skills, MCP, permissions) but almost no opinions about how to use them. That's great for expert teams and overwhelming for a solo operator.

The kit encodes one opinion, consistently: **the difference between a senior engineer and a hobbyist is judgment about blast radius, not raw coding ability.** The kit makes that judgment automatic through deterministic guardrails, specialist review loops, and discipline about when to plan, when to verify, and when to stop.

Three principles govern every file in this kit:

1. **Split the doing from the grading.** The agent that writes code never grades its own output. Writer/Reviewer always. `verification-auditor` runs in a fresh context so it can't be rationalizing its own choices.
2. **Specs are contracts.** A plan without a verifiable criterion isn't a plan — it's intention. Every step must produce something you can point at and say "this, on that line, proves it shipped."
3. **Session health is non-negotiable.** Context over 70%, three wrong answers, or two hours idle all trigger a checkpoint. The best session is the one that ends before it degrades.

## The four configuration surfaces

Claude Code gives you four places to encode behavior. The kit uses all of them, with strict separation of concerns.

### 1. Memory (`CLAUDE.md` + imports)

Loaded at session start, merged, treated as **context** — about 80% adherence. Good for:

- Project overview and tech stack
- Conventions that require judgment ("prefer editing existing files to creating new ones")
- Known pitfalls (accumulated corrections, one line each)
- Taste: how to talk, how terse to be, when to ask

**Bad for:** safety-critical rules. "Never commit secrets" belongs in a hook, not here.

Loaded in this order (later overrides earlier):

1. Enterprise policy (`/Library/Application Support/ClaudeCode/CLAUDE.md` on macOS; rarely used by individuals)
2. User-level `~/.claude/CLAUDE.md` — cross-project you
3. Project-level `./CLAUDE.md` — team-shared, committed
4. Subdirectory `./<subdir>/CLAUDE.md` — local overrides
5. `./CLAUDE.local.md` — personal project scratch, gitignored

`@file` imports work up to depth 5. The kit uses imports extensively: project `CLAUDE.md` imports `@.claude/rules/kit-discipline.md` + `@MODEL_NOTES.md` so every session loads the kit's workflow rules and model knobs without touching project-specific content.

### 2. Hooks (`.claude/hooks/*.sh`, wired in `settings.json`)

Deterministic shell commands that fire on lifecycle events. **100% adherence** — the model cannot reason its way past them.

Events the kit uses:

- **`PreToolUse`** (fires before every tool call) — matchers `Write|Edit|MultiEdit` for write-time checks, `Bash` for command-time checks.
- **`PostToolUse`** — the kit uses this for `format-on-save.sh`.
- **`SessionStart`** — injects house rules into context.
- **`Notification`** — the kit hooks context-pressure notifications to remind about `/checkpoint`.

Exit code semantics:

- `0` — allow the tool call.
- `2` — block and show stderr to Claude. The model then self-corrects.
- Other nonzero — non-blocking failure.

Input arrives on stdin as JSON. `jq` is the standard parsing tool. The kit's hooks all follow the pattern:

```bash
json="$(cat)"
file="$(printf '%s' "$json" | jq -r '.tool_input.file_path // ""')"
# ... decide ...
echo "BLOCKED: <reason and what to do instead>" >&2
exit 2
```

The kit ships six hooks:

| Hook | Event | Purpose |
|---|---|---|
| `block-secrets.sh` | PreToolUse on Write/Edit/MultiEdit | Block `.env*` writes and inline secret patterns |
| `protect-bash.sh` | PreToolUse on Bash | Block destructive / data-loss / wrong-package-manager commands |
| `forbid-dangerous-patterns.sh` | PreToolUse on Write/Edit/MultiEdit | Block known footguns (JSONB `= ANY(uuid[])`, `'use cache'` + dynamic APIs) |
| `format-on-save.sh` | PostToolUse on Write/Edit/MultiEdit | Run prettier on ts/tsx/json/md/css/yml |
| `session-start-banner.sh` | SessionStart | Inject house rules into context |
| `context-warn.sh` | Notification | Suggest `/checkpoint` when context pressure rises |

### 3. Slash commands (`.claude/commands/*.md`)

Markdown files with YAML frontmatter. User types `/<name> <args>` and the body runs as a prompt, with `$ARGUMENTS` substituted and `!<cmd>` shelling out.

Frontmatter keys:

- `description:` — shown in `/help`.
- `argument-hint:` — optional, suggests expected args.
- `allowed-tools:` — optional, scopes which tools the command can call.
- `model:` — optional (`sonnet` / `opus` / `haiku` / `inherit`).

The kit's commands are workflows, not one-shots. `/pr` invokes `verification-auditor` and `pr-describer`. `/ship-it` chains `make quality` → `npm test` → `make docs-check` → secret scan → visual-validator → eval suite. `/sharpen` delegates to `prompt-auditor`.

Keep commands short — they're prompts, not scripts. If a command needs a lot of context, make it invoke a subagent.

### 4. Subagents (`.claude/agents/*.md`)

Specialized workers with their own system prompts, running in separate context windows. Frontmatter:

- `name:` — kebab-case, used to invoke.
- `description:` — Claude uses this to auto-delegate; `use proactively` encourages aggressive routing.
- `tools:` — comma-separated. Omit to inherit parent's tools.
- `model:` — `sonnet` / `opus` / `haiku` / `inherit`. `inherit` is the default and lets model upgrades propagate.

Why subagents exist: they keep the parent context clean during long exploratory work, and they enforce the Writer/Reviewer split by running the reviewer in a fresh window.

The kit ships 14 subagents. Three carry the most weight:

- **`supervisor`** (opus) — reads the plan, picks specialists, delegates in parallel via the `Task` tool, synthesizes, returns one decision. Never writes code itself.
- **`verification-auditor`** (opus, fresh context) — reads the plan source (TodoWrite / plan file / Spec Kit spec / git log), reads the diff, returns PASS with file:line or FAIL per plan item. Hard-blocks `/pr` on missing evidence.
- **`security-reviewer`** (opus, read-only) — OWASP Top 10 + LLM Top 10. Hard-fails on secrets in code, raw SQL, missing authz, `dangerouslySetInnerHTML` without sanitization, LLM system prompts containing secrets.

The other 11 are tactical specialists: `code-reviewer`, `test-writer`, `debugger`, `db-migration-expert`, `docs-writer`, `accessibility-auditor`, `performance-analyzer`, `pr-describer`, `dependency-auditor`, `prompt-auditor`, `visual-validator`.

## The gate stack

A feature flows through these gates. Each gate can halt. The stack is the kit's operational core.

```
┌──────────────────────────────────────────┐
│ /sharpen  → prompt-auditor scores 8D     │  "is this a real task?"
└──────────────────────────────────────────┘
                 ↓ (score ≥ 8/10)
┌──────────────────────────────────────────┐
│ /plan     → drafts plan, enters plan mode │  "what will we do?"
└──────────────────────────────────────────┘
                 ↓ (user approves)
┌──────────────────────────────────────────┐
│ supervisor → specialists in parallel      │  "do it, review in flight"
└──────────────────────────────────────────┘
                 ↓
┌──────────────────────────────────────────┐
│ /verify-plan → cite file:line per item    │  "did it ship?"
└──────────────────────────────────────────┘
                 ↓ (GO)
┌──────────────────────────────────────────┐
│ /review + /security-review + /a11y-audit  │  "fresh eyes, adversarial"
│ + /validate-visual (if UI)                │
└──────────────────────────────────────────┘
                 ↓
┌──────────────────────────────────────────┐
│ /ship-it   → pre-deploy checklist         │  "would we ship this?"
└──────────────────────────────────────────┘
                 ↓ (GO)
┌──────────────────────────────────────────┐
│ /pr        → pr-describer + auditor again │  "open the PR"
└──────────────────────────────────────────┘
```

Three properties worth highlighting:

1. **Every gate is optional and context-dependent.** A typo fix skips `/sharpen`, `supervisor`, `/security-review`, visual validation. A payment code change hits every gate.
2. **The reviewer gates (verify-plan, review, security-review) run in fresh contexts or read-only.** No self-grading.
3. **`/pr` is the only command that pushes state to the outside world.** Everything before it is reversible.

## Session health

The kit treats the session like a piece of infrastructure with capacity limits.

### Context window

Claude Code session performance degrades as context fills. Real observed breakpoints:

- `< 50%` — all good, green on the status line.
- `50–70%` — yellow. Think about what can be offloaded.
- `> 70%` — red. Performance drops noticeably. Checkpoint and restart.

The kit's `statusLine` in `settings.json` calls `status-line.sh`, which reads session info from stdin and emits one colored line. `context-warn.sh` fires on Notification events and nudges toward `/checkpoint`.

### The three-wrong rule

If Claude has been wrong three times in a row on the same thing, the accumulated context is misleading the model. Don't try a fourth time. `/checkpoint`, `/clear`, restart with a fresh plan.

### HANDOFF.md

`/checkpoint` writes a structured handoff to `HANDOFF.md` at repo root (gitignored). Fields: goal, status, done, pending, on disk vs committed, next-session read-first, open questions, notes.

Tomorrow's `/onboard` reads `HANDOFF.md` first. The daily rhythm is end-with-checkpoint, start-with-onboard.

## The install flow (`setup.sh`)

`setup.sh` is idempotent. Re-running is a no-op if the kit is already in place.

Two modes:

1. **Project** (default) — installs `.claude/`, `MODEL_NOTES.md`, `OPERATING_MANUAL.md`, `.mcp.json` into the current directory. Generates a minimal `CLAUDE.md` if none exists; prepends kit imports if one does. Merges kit entries into `.gitignore` without overwriting existing entries. Detects stack (package.json / pyproject.toml / etc.) and reports. Runs `gitleaks detect` if available.

2. **User-level** (`--user-level`) — installs `~/.claude/CLAUDE.md` + `~/.claude/settings.json` from the kit's `user/` subdir.

All existing files are backed up with timestamp before overwriting.

The script reads from a kit source directory — by default, the directory the script lives in. Override via `CLAUDE_KIT_SOURCE=<path>`. This means the common pattern is:

```bash
git clone https://github.com/stefanvekta/claude-code-kit ~/claude-code-kit
# ... later, in any project
~/claude-code-kit/setup.sh
```

And `setup.sh` picks up the latest state of `~/claude-code-kit/`.

## Kit discipline (what lives in `.claude/rules/kit-discipline.md`)

The kit imports one rule file into every project's `CLAUDE.md`: `kit-discipline.md`. It encodes the workflow gates as written rules so Claude sees them every session:

- Any task described in fewer than three sentences runs through `/sharpen` first.
- Any plan with more than two steps must be tracked in TodoWrite.
- No TodoWrite item is marked completed until `verification-auditor` confirms it.
- Any feature larger than a single-file change invokes `supervisor`.
- UI changes require `visual-validator`. LLM changes require the eval suite.
- Context above 70% without `/checkpoint` is a smell. Three wrong answers means `/clear`.
- Never `--no-verify`, `--no-gpg-sign`, `--force` push, direct commit to `main`, or `npm publish` from automation.

These are both advisory (in the file, ~80% adherence) and deterministic (the matching hooks enforce the destructive ones at 100%).

## Model considerations

The kit's subagents pick models thoughtfully:

- **Opus** for the hardest reasoning and fresh-context review. `supervisor`, `verification-auditor`, `security-reviewer`, `db-migration-expert`, `prompt-auditor`. These are the load-bearing agents where precision matters.
- **`inherit`** (default Sonnet) for the bulk of specialists. `code-reviewer`, `test-writer`, `debugger`, `docs-writer`, `accessibility-auditor`, `performance-analyzer`, `pr-describer`, `dependency-auditor`, `visual-validator`. Fast and strong enough.
- **Haiku** not directly used by the kit, but the `Explore` built-in uses it for read-only codebase search.

Model-specific details live in [MODEL_NOTES.md](../MODEL_NOTES.md). When a new Claude ships, update `MODEL_NOTES.md` — not every agent file. `inherit` propagates changes.

## Permissions model

`.claude/settings.json` has three lists:

- **`allow`** — auto-approve. Broad patterns for safe ops (`Bash(git status:*)`, `Bash(npm run test:*)`, `Bash(npx turbo:*)`).
- **`deny`** — hard-block. Destructive ops (`Bash(rm -rf /:*)`, `Bash(git push --force:*)`, `Write(./.env)`).
- **`ask`** — prompt for approval. Moderate-risk ops (`Bash(git push:*)`, `Bash(npm install:*)`, `Bash(gh pr merge:*)`).

The permission layer complements hooks. Permissions are pattern-matched before tool execution; hooks fire on every invocation. Together they give both "no, not that command" and "no, not that kind of action."

Auto mode (Shift+Tab to cycle) routes permission prompts to a classifier model that blocks only actually risky things. Safer than `--dangerously-skip-permissions`.

## MCP (Model Context Protocol)

`.mcp.json` at project root registers MCP servers. The kit ships one registration: Playwright MCP via `npx -y @playwright/mcp@latest`, used by `visual-validator` to walk real browser flows.

First invocation downloads a headless browser (~200 MB). Keychain prompt on macOS. After that it's cached under `~/.cache/ms-playwright/`.

Add your own MCP servers to `.mcp.json` as needed — filesystem, github, postgres, linear, sentry, context7, sequential-thinking, brave-search, memory — see the ecosystem at `claude.com/plugins`.

## CI integration

The kit provides two CI workflows as templates (copy to `.github/workflows/` in your project):

1. **`eval.yml`** (implied by the eval suite) — runs `npm run eval` against Anthropic with a repo secret for the API key. Uploads `evals/results/` as a 7-day artifact.
2. **`model-release-watch.yml`** — Mondays 09:00 UTC + manual dispatch. Polls Anthropic's release notes, POSTs a payload to the `CLAUDE_ROUTINE_WEBHOOK` secret (if set) to wake the `sync-kit` Routine.

The kit also pairs well with existing CI: run `/ship-it` locally before pushing, let CI run the same gates (quality, tests, security, build, docs, e2e, eval) to keep main green.

## Routines (manual setup)

Routines are scheduled Claude sessions running in Anthropic's cloud. They can't be created from a Claude Code session — set them up at [claude.ai/code/routines](https://claude.ai/code/routines).

The kit recommends two:

1. **`sync-kit`** (weekly, Sundays 21:00) — research pass across Claude Code / OWASP / your stacks / model releases / LLM best practices; opens a PR with proposed kit updates.
2. **`eval-review`** (weekly, Fridays 17:00) — pulls worst LLM traces from the week, captures each as a regression fixture, opens a PR.

Full setup instructions are in `OPERATING_MANUAL.md` (copied to each project by `setup.sh`).

## Extending the kit

Three layers of extension, in order of how often you'll reach for them:

1. **Project-specific rules** — `.claude/rules/stack.md` (your stack's exact commands) and `.claude/rules/project-conventions.md` (non-obvious conventions). Import both into `CLAUDE.md`.
2. **Project-specific commands and agents** — drop `.claude/commands/<name>.md` or `.claude/agents/<name>.md` files. Commit them.
3. **Project-specific hooks** — drop `.claude/hooks/<name>.sh`, `chmod +x`, wire in `.claude/settings.json`. Every hook is a deterministic check you're willing to run on every applicable tool call.

When a command or hook proves itself useful across projects, promote it to the kit repo (this repo). When it stops earning its keep, delete it.

## What the kit deliberately does not do

- **Enforce coding style beyond prettier.** That's a linter's job.
- **Run your tests.** The kit tells `/test` to run `npm test` or similar — it doesn't try to be a test runner.
- **Replace your IDE.** Claude Code is a CLI. The kit lives in the CLI.
- **Manage your infrastructure.** No Terraform, no Kubernetes, no deploy orchestration. Those live in your project.
- **Pretend to know your codebase.** Every rule that references a specific file path is in `.claude/rules/` — scoped to the project — not in a command or agent.
- **Hide the cost.** Routines, evals, and Opus-tier specialists cost money. The cost envelope in `README.md` is honest; adjust as you measure.
