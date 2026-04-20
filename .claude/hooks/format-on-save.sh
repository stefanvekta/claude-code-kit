#!/usr/bin/env bash
# PostToolUse hook: format files Claude just wrote. Non-blocking — never fails the tool call.
# Scoped to ts/tsx/js/jsx/json/md/css. Prettier is already installed at repo root.

set -u

json="$(cat)"
file="$(printf '%s' "$json" | jq -r '.tool_input.file_path // ""')"
[ -z "$file" ] && exit 0
[ ! -f "$file" ] && exit 0

# Only format files inside the project. $CLAUDE_PROJECT_DIR is set by Claude Code.
case "$file" in
  "$CLAUDE_PROJECT_DIR"/*) : ;;
  *) exit 0 ;;
esac

# Skip backups and node_modules.
case "$file" in
  *.backup-*|*/node_modules/*|*/.next/*|*/dist/*|*/.turbo/*) exit 0 ;;
esac

case "$file" in
  *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs|*.json|*.jsonc|*.md|*.mdx|*.css|*.scss|*.yml|*.yaml)
    (cd "$CLAUDE_PROJECT_DIR" && npx --no-install prettier --write "$file" >/dev/null 2>&1) || true
    ;;
esac

exit 0
