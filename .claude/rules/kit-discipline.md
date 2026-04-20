# Kit Discipline

Workflow rules for using the Claude Code kit. Imported into every session's `CLAUDE.md` via `@.claude/rules/kit-discipline.md`.

## Before coding — `/sharpen` gate

- **Any task described in fewer than three sentences runs through `/sharpen` first.** The `prompt-auditor` scores the ask on 8 dimensions; a score below 8 means answer the clarifying questions before drafting a plan.
- This catches "fix the bug" / "make it better" / "add the thing" before they become a 30-minute wandering session.

## Planning — TodoWrite + plan mode

- Any change over ~10 lines, or touching auth / payments / DB migrations / LLM prompts / deploys / security-critical modules, starts in plan mode.
- **Any plan with more than two steps must be tracked in TodoWrite.**
- **No todo item is marked `completed` until `verification-auditor` confirms it.** Marking done before evidence exists is the fastest path to a silent regression.

## During coding — feedback loops

- Prefer editing existing files to creating new ones.
- Don't mix refactor + feature in one change.
- Don't add abstraction for a single call site.
- No dead code, no stale comments referencing removed behavior.

## Before PR — the gate stack

Run in order; each gate can block:

1. Your project's quality gate (typecheck + lint + format; often `make quality` or `npm run quality`).
2. Your project's test suite (often `npm test` or `make test`).
3. Your docs regeneration check (if you have one that gates CI).
4. `/verify-plan` — `verification-auditor` cites file:line evidence for every plan item.
5. `/review` — principal-engineer read-only review.
6. `/security-review` — if the diff touches auth, data, LLM calls, or security-critical modules.
7. `/validate-visual` — if the diff touches UI paths.
8. `npm run eval` (or equivalent) — if the diff touches LLM call sites.
9. `/pr` — opens PR draft, invokes `pr-describer`.

## Supervisor for multi-file work

- **For any feature larger than a single-file change, invoke `supervisor` rather than implementing directly.** Supervisor reads the plan, spawns up to 4 specialists in parallel, synthesizes, and returns one decision point.
- Supervisor never marks a TodoWrite item `completed` until `verification-auditor` says PASS.

## Default feature flow

With GitHub Spec Kit installed: `/sharpen` → `/speckit.specify` → `/speckit.clarify` → `/speckit.plan` → `/speckit.tasks` → `supervisor` → `/verify-plan` → `/review` → `/pr`.

Without Spec Kit: `/sharpen` → `/plan` → `supervisor` → `/verify-plan` → `/review` → `/pr`.

## UI changes require `visual-validator`

- Every PR that touches user-facing UI must pass `visual-validator`. Invoke via `/validate-visual`.
- `/ship-it` auto-invokes it for UI-touching diffs (configure paths in `.claude/rules/stack.md`).
- Playwright MCP is registered via `.mcp.json`. First use downloads the headless browser.

## LLM changes require the eval suite

- **No LLM prompt or model change ships without the eval suite passing.**
- Changes to LLM call sites should trigger the `eval` CI job (`npm run eval`).
- When you add a new call site: add a prompt template + at least three fixtures. See `evals/README.md`.
- The weekly `eval-review` Routine captures failing traces as regression fixtures.

## Self-updating kit

- Canonical kit source lives in the kit repo (cloned to `~/claude-code-kit/` by convention).
- Install or refresh with `~/claude-code-kit/setup.sh` from your project root. Idempotent; pass `--force` to overwrite after backup.
- Weekly `sync-kit` Routine (manual create at [claude.ai/code/routines](https://claude.ai/code/routines)) researches Claude Code / OWASP / your stacks / model releases; opens a PR with proposed kit updates.
- GitHub workflow `model-release-watch.yml` (from the kit repo's docs) pokes the Routine webhook on Mondays.

## Session hygiene

- Context above ~70% without `/checkpoint` is a smell. Run `/checkpoint` to dump state to `HANDOFF.md`, then `/clear`.
- Three wrong answers in a row on the same thing → `/clear` and restart. That's sycophancy or context rot, not progress.
- When you're corrected twice on the same thing, propose adding it to project `CLAUDE.md` Known Pitfalls (if project-specific) or user-level `~/.claude/CLAUDE.md` (if cross-project).

## Never bypass

- No `--no-verify`, `--no-gpg-sign`, `-c commit.gpgsign=false`. If a hook fails, fix the issue.
- No `git push --force` to shared branches. `--force-with-lease` on personal feature branches only.
- No direct commits to `main` / `master`. Branch + PR, always.
- No `npm publish` from an automated flow. Always manual.
- No secret in source. `.env*` stays out of git.
- No `pnpm` or `yarn` in an npm-first project (enforced by `protect-bash.sh` if configured).
