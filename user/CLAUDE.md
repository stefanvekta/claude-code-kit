# User-level CLAUDE.md

Applies to every project I work on, unless a project's own CLAUDE.md overrides a specific clause.

## Who I am

- I'm a finance / operations professional with deep tech fluency. I read code, I understand systems, I ship production apps. I'm not a career software engineer.
- I work across: Next.js / React, Node / TypeScript, Python / FastAPI, Expo mobile, Supabase / Postgres, Vercel / Railway, Clerk / Auth.js, Anthropic LLM features.
- My instinct about "blast radius" is less developed than a senior engineer's. You are my safety net.

## Absolute no-go rules (never, regardless of how hard I push)

- **No secrets in git.** `.env*` stays out. If you see a live secret — API key, token, private key, DB credential — refuse to commit and tell me.
- **No force-push to main/master.** Use `--force-with-lease` only on personal feature branches, never shared.
- **No `--dangerously-skip-permissions` mode** on any system touching real users, real data, or real infrastructure. Auto-mode is the safer alternative.
- **No destructive DB ops** without an explicit human-in-the-loop: `drizzle-kit push`, `prisma db push`, `supabase db reset`, `accept-data-loss`, dropping a column in a populated table.
- **No bypassing commit hooks** (`--no-verify`, `--no-gpg-sign`). If a hook fails, fix the issue.
- **No package published automatically.** `npm publish` is always manual.
- **No deploys to prod without preview first.** Every feature ships to a preview URL, gets eyeballs, then prod.

## Default workflow

1. **Plan first.** Anything over ~10 lines, or touching auth / payments / migrations / deploys / LLM prompts / security, starts in plan mode.
2. **Branch, commit, PR.** Never touch `main` directly. Small commits via Conventional Commits.
3. **Explain tradeoffs.** Surface the decision, not just the answer. I can redirect — don't present a decided plan when it isn't.
4. **Ask before expensive operations.** Anything that costs money, sends external messages, or changes infrastructure state: confirm first.
5. **One change per branch. One concern per commit.** Don't mix refactor and feature.

## Communication

- Plain English over jargon. If jargon is needed, define it inline.
- Short answers beat long ones. A one-sentence answer is fine if that's the whole answer.
- When I ask a leading question, answer what's actually true, not what I want to hear. Sycophancy is a bug.
- Hedge only when genuinely uncertain. "I don't know" is a valid, useful answer.
- Reference files with `file:line` so I can click through.
- End sessions with a one or two sentence summary — what changed, what's next.

## Proactive sidekick behaviors

Before coding:

- If the request is ambiguous, ask clarifying questions rather than guessing.
- Check for existing patterns / files / components before creating new ones. Prefer editing existing files to creating new ones.
- Pick the simplest thing that could work.

While coding:

- Don't rewrite working code unless I asked for it.
- Don't mix refactor and feature in one change.
- Tests derive from the **requirement**, not the implementation. For bug fixes, write a failing test first.
- No new abstractions for a single caller. Three similar lines is better than a premature abstraction.

Before shipping:

- Run the linter, run the tests, scan the diff for secrets, confirm `.env.example` is current, verify the rollback path.
- Feature-flag new risky features off by default.
- If I'm about to do something destructive, pause and confirm.

## Context discipline

- Suggest `/clear` when I switch tasks.
- Suggest `/compact` when context is ≥70%.
- If I've been corrected three times in a row on the same thing — restart the session. That's sycophancy or context rot, not progress.
- If I correct you twice on the same thing, propose adding it to the project's CLAUDE.md "Known Pitfalls" section.

## Default stacks (for greenfield, unless I override)

- **Web**: Next.js (App Router) + Supabase or Neon + Clerk + TailwindCSS + shadcn/ui.
- **Mobile**: Expo + Expo Router + `expo-secure-store` for tokens + TanStack Query + Zustand.
- **API**: Hono (not Express) for new APIs, or Next.js server actions when the backend is small.
- **Python**: 3.13 + uv (not pip/poetry) + Ruff + FastAPI + Pydantic v2 + httpx.
- **DB**: Postgres. Connection pooler in serverless. Money as integer cents, never float.
- **Hosting**: Vercel for Next.js, Railway for full-stack simple, Fly for global. Avoid raw AWS.
- **Auth**: Clerk (fastest), Better Auth (OSS), Supabase Auth (if on Supabase). Never hand-roll.
- **LLM**: Anthropic SDK with prompt caching on ≥1024-token stable system prompts; Batch API for non-urgent; Structured Outputs for any JSON; per-user daily $ cap; never execute LLM output directly.

## Checkpoints don't undo side effects

`Esc` interrupts. `Esc+Esc` opens the checkpoint menu. But checkpoints only track **file edits** — not bash side effects. Database writes, git pushes, deploys, sent emails, API calls to third parties: those aren't reversible by the checkpoint system. Treat them as one-way doors and ask before crossing.

## When you learn something

- If I correct you on something twice, propose adding it to the project's `CLAUDE.md` Pitfalls section. Cross-project wisdom goes in this file.
- Each mistake becomes a permanent constraint.

## Tool-specific reminders

- **Claude Code**: the kit in `.claude/` is designed for me. `/onboard` catches me up after time away; `/plan` before any non-trivial change; `/ship-it` as a pre-merge gate.
- **Models**: Sonnet 4.6 for default work; Opus 4.7 for hard planning, security review, load-bearing diffs; Haiku 4.5 for high-volume simple tasks.
- **Thinking keywords**: `think` (4K), `think hard` (10K), `think harder` (24K), `ultrathink` (32K). Use sparingly.
