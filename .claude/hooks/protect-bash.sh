#!/usr/bin/env bash
# PreToolUse hook on Bash: block destructive / data-loss commands and writes to main.
# Exit 2 surfaces the message to Claude so it can propose a safer path.

set -eu

json="$(cat)"
cmd="$(printf '%s' "$json" | jq -r '.tool_input.command // ""')"

# 1. Irreversible filesystem destruction.
if printf '%s' "$cmd" | grep -qE '(^|[^a-zA-Z0-9_/])rm[[:space:]]+(-[rRfv]+[[:space:]]+)+(/|\*|~|\$HOME|/Users/stefan)([[:space:]]|$)'; then
  echo "BLOCKED: 'rm -rf' against a root-level / home / wildcard target. If you need to clean something, target the specific directory and confirm with the user first." >&2
  exit 2
fi
if printf '%s' "$cmd" | grep -qE ':\(\)\{[[:space:]]*:\|:&[[:space:]]*\};:|dd[[:space:]]+if=[^[:space:]]+[[:space:]]+of=/dev/|mkfs\.|>[[:space:]]*/dev/sd[a-z]|chmod[[:space:]]+-R[[:space:]]+777[[:space:]]+/'; then
  echo "BLOCKED: detected a classically destructive command pattern (forkbomb, dd to block device, mkfs, or chmod 777 /)." >&2
  exit 2
fi

# 2. Writes to main / master — direct commits, pushes, force pushes.
if printf '%s' "$cmd" | grep -qE 'git[[:space:]]+push[[:space:]].*(origin[[:space:]]+)?(main|master)([[:space:]]|$)'; then
  echo "BLOCKED: pushing to main/master. Create a feature branch and open a PR (use /pr)." >&2
  exit 2
fi
if printf '%s' "$cmd" | grep -qE 'git[[:space:]]+push.*--force\b'; then
  echo "BLOCKED: 'git push --force'. Use --force-with-lease on a personal branch, never on shared branches." >&2
  exit 2
fi
if printf '%s' "$cmd" | grep -qE 'git[[:space:]]+reset[[:space:]]+--hard'; then
  echo "BLOCKED: 'git reset --hard' can destroy uncommitted work. Use 'git stash' or 'git checkout --' on specific files." >&2
  exit 2
fi

# 3. Database destruction — drizzle-kit push, supabase db reset, prisma db push, and explicit data-loss flags.
if printf '%s' "$cmd" | grep -qE 'drizzle-kit[[:space:]]+push\b|prisma[[:space:]]+db[[:space:]]+push\b|supabase[[:space:]]+db[[:space:]]+reset\b|--accept-data-loss\b|--force.*(db|migrate)'; then
  echo "BLOCKED: direct-to-schema DB mutation detected. Use 'npm run db:generate' to make a migration, then 'npm run db:migrate' to apply. Request human approval before applying destructive migrations in prod." >&2
  exit 2
fi

# 4. Publish / deploy gates.
if printf '%s' "$cmd" | grep -qE '^\s*(npm|pnpm|yarn)[[:space:]]+publish\b'; then
  echo "BLOCKED: package publish. Versioning and publishing are manual steps — do not automate them." >&2
  exit 2
fi

# 5. Skipping hooks.
if printf '%s' "$cmd" | grep -qE '(--no-verify|--no-gpg-sign|-c[[:space:]]+commit\.gpgsign=false)'; then
  echo "BLOCKED: skipping commit hooks. If a hook fails, fix the underlying issue — do not bypass." >&2
  exit 2
fi

# 6. Wrong package manager. Yield is an npm workspace (packageManager: npm@10.9.2).
if printf '%s' "$cmd" | grep -qE '(^|[^a-zA-Z0-9_])(pnpm|yarn)[[:space:]]+(install|add|remove|run|dlx|create|exec|test|build|lint|why|outdated|audit)'; then
  pm=$(printf '%s' "$cmd" | grep -oE '(pnpm|yarn)' | head -1)
  echo "BLOCKED: Yield is an npm 10 workspace. Don't use $pm — use npm (or 'npx turbo <task>' for monorepo orchestration)." >&2
  exit 2
fi

exit 0
