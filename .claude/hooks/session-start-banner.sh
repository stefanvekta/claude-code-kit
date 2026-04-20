#!/usr/bin/env bash
# SessionStart hook: inject Yield-specific house rules into the session context.

cat <<'EOF'
Yield kit reminders (loaded by .claude/hooks/session-start-banner.sh):

- Plan mode for any change >10 lines, or anything touching auth / payments / migrations / deploys / LLM prompts.
- Branch off main; never commit to main. PRs only (use /pr).
- Before shipping: `make quality` then `npm test` then `make docs-check`.
- Destructive DB ops (`drizzle-kit push`, `db:reset`, data-loss flags) are blocked by hooks — use `npm run db:generate` + `npm run db:migrate` and request human approval on destructive migrations.
- Secrets live in .env; never write them into source. block-secrets.sh will refuse inline keys.
- Engine package is pure TS (no web/DB imports). Attribution/controller/encyclopedia are patent-critical — request security-reviewer.
- CPV shows up on every spend/outcome surface. That's the product.
- Context above ~70%: checkpoint (Phase 2: /checkpoint) and consider /clear.
EOF
exit 0
