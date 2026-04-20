---
description: Create one or more cohesive commits from the working tree, using Conventional Commits.
argument-hint: [optional scope]
allowed-tools: Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git add:*), Bash(git commit:*)
---

Group the working-tree changes into logically cohesive commits and author them. Never push.

Review:

- `!git status`
- `!git diff HEAD`
- Recent style via `!git log --oneline -15`

Rules:

- **Conventional Commits** with the type enum from `commitlint.config.ts`: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `security`, `perf`, `revert`. Subject imperative, ≤72 chars.
- Stage specific files by name — never `git add -A` if untracked paths include `.env*`, `node_modules`, build outputs, or large binaries.
- Pause and ask the user before committing if diffs touch: `packages/engine/src/attribution|controller|encyclopedia/**`, `packages/web/src/lib/auth.ts`, migration files, payment/billing code, or anything in `.github/workflows/`.
- Claude Code appends a `Co-Authored-By` footer automatically via `includeCoAuthoredBy: true`. Do not hand-roll it.
- Use a HEREDOC for the commit message to preserve formatting:

```
git commit -m "$(cat <<'EOF'
type(scope): subject

Optional body explaining the why (not the what). Wrap at 72.
EOF
)"
```

Never `--no-verify`. If the commitlint or lint-staged hook rejects the commit, fix the underlying issue and create a new commit — never amend or bypass.

If `$ARGUMENTS` provides a scope, use it as the conventional-commit scope prefix.
