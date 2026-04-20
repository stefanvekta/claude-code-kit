---
description: Open a PR from the current branch against main.
allowed-tools: Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git branch:*), Bash(git push:*), Bash(gh:*), Read, Grep, Glob
---

Open a PR from the current branch against `main`.

Protocol:

1. Confirm you are not on `main` (`!git rev-parse --abbrev-ref HEAD`). If on main, stop.
2. Confirm branch tracks a remote; push with `git push -u origin HEAD` if not. Never `--force`.
3. Gather evidence:
   - `!git diff main...HEAD --stat`
   - `!git log main...HEAD --oneline`
4. **Invoke the `verification-auditor` subagent** (Phase 2) against the diff + the original plan (if any plan file exists at `/Users/stefan/.claude/plans/*.md` referenced by the current session, or via TodoWrite state). Incomplete plan items become open checkboxes in the PR body — do not silently drop them.
5. Invoke the `pr-describer` subagent to draft the title and body.
6. Create the PR as draft if CI hasn't run yet:

```
gh pr create --draft --title "<title>" --body "$(cat <<'EOF'
## Summary
- …

## Test plan
- [ ] `make quality`
- [ ] `npm test`
- [ ] `make docs-check` (if API / schema changed)
- [ ] Visual validator (Phase 3, if UI changed)

## Risk / Rollback
- …

🤖 Generated with [Claude Code](https://claude.com/claude-code)
EOF
)"
```

7. Run `gh pr view --web=false` and return the PR URL to the user.

Never `gh pr merge` from this command. Never `--force`.
