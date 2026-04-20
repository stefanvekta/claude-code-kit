#!/usr/bin/env bash
# statusLine command: emit one line for the Claude Code status bar.
# Reads session info from stdin as JSON, adds git branch + context health.
# Exit 0 always; prints exactly one line.

set -u

json="$(cat 2>/dev/null || echo '{}')"

# Fields we try to pull — names vary across Claude Code versions; we default gracefully.
model="$(printf '%s' "$json" | jq -r '(if (.model | type) == "object" then (.model.display_name // .model.id) else .model end) // "claude"' 2>/dev/null || echo claude)"
[ -z "$model" ] || [ "$model" = "null" ] && model="claude"
cwd="$(printf '%s' "$json" | jq -r '(if (.workspace | type) == "object" then .workspace.current_dir else .workspace end) // .cwd // ""' 2>/dev/null || echo "")"
cost_usd="$(printf '%s' "$json" | jq -r '.cost.total_cost_usd // .cost_usd // .cost // empty' 2>/dev/null)"
ctx_pct="$(printf '%s' "$json" | jq -r '.context.percentage // .context_percent // .context.used_percentage // empty' 2>/dev/null)"
dur_sec="$(printf '%s' "$json" | jq -r '.duration.api_duration_ms // .duration_ms // empty' 2>/dev/null)"

# Repo + branch — cheap git calls.
branch=""
if [ -n "$cwd" ] && [ -d "$cwd/.git" ]; then
  branch="$(cd "$cwd" && git rev-parse --abbrev-ref HEAD 2>/dev/null || true)"
fi

# Colors (ANSI).
GREEN='\033[32m'
YELLOW='\033[33m'
RED='\033[31m'
DIM='\033[2m'
RESET='\033[0m'

# Context health color.
ctx_color="$DIM"
ctx_display="—"
if [ -n "$ctx_pct" ]; then
  ctx_int=${ctx_pct%.*}
  if [ "$ctx_int" -ge 70 ] 2>/dev/null; then
    ctx_color="$RED"
  elif [ "$ctx_int" -ge 50 ] 2>/dev/null; then
    ctx_color="$YELLOW"
  else
    ctx_color="$GREEN"
  fi
  ctx_display="${ctx_int}%"
fi

# Cost / duration display.
cost_display="—"
if [ -n "$cost_usd" ] && [ "$cost_usd" != "null" ]; then
  cost_display="\$$(printf '%.2f' "$cost_usd" 2>/dev/null || echo "$cost_usd")"
fi
dur_display=""
if [ -n "$dur_sec" ] && [ "$dur_sec" != "null" ] && [ "$dur_sec" != "empty" ]; then
  dur_min=$(( dur_sec / 60000 ))
  dur_display=" · ${dur_min}m"
fi

# Compose one line. Labels intentionally short.
branch_display=""
[ -n "$branch" ] && branch_display=" · ⎇ $branch"

printf "%b%s%b%s · ctx %b%s%b · %s%s\n" \
  "$DIM" "$model" "$RESET" \
  "$branch_display" \
  "$ctx_color" "$ctx_display" "$RESET" \
  "$cost_display" "$dur_display"
