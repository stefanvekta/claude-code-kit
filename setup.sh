#!/usr/bin/env bash
#
# Claude Code kit — idempotent bootstrap.
#
# Installs the kit into the current directory as a project, or into
# ~/.claude/ as a user-level setup. Sources from the directory this script
# lives in (or $CLAUDE_KIT_SOURCE if set).
#
# Usage:
#   /path/to/setup.sh                # project-level install in $PWD
#   /path/to/setup.sh --user-level   # user-level install into ~/.claude/
#   /path/to/setup.sh --force        # overwrite existing files (after timestamped backup)
#   /path/to/setup.sh --help         # this message
#
# Idempotent: re-running with no flags is a no-op when kit is already in place.

set -euo pipefail

# Default KIT_SOURCE to the directory this script lives in. That way
# `git clone https://github.com/stefanvekta/claude-code-kit ~/claude-code-kit && ~/claude-code-kit/setup.sh`
# works without extra env vars.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_SOURCE="${CLAUDE_KIT_SOURCE:-$SCRIPT_DIR}"
MODE="project"
FORCE=0
TS="$(date +%Y%m%d-%H%M%S)"

print_help() {
  cat <<'EOF'
Claude Code kit — idempotent bootstrap.

Installs the kit into the current directory as a project, or into
~/.claude/ as a user-level setup. Sources from the directory this script
lives in (or $CLAUDE_KIT_SOURCE if set).

Usage:
  /path/to/setup.sh                # project-level install in $PWD
  /path/to/setup.sh --user-level   # user-level install into ~/.claude/
  /path/to/setup.sh --force        # overwrite existing files (after timestamped backup)
  /path/to/setup.sh --help         # this message

Idempotent: re-running with no flags is a no-op when kit is already in place.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --user-level) MODE="user" ;;
    --force) FORCE=1 ;;
    --help | -h)
      print_help
      exit 0
      ;;
    *)
      echo "Unknown arg: $1" >&2
      exit 1
      ;;
  esac
  shift
done

log() { printf '  %s\n' "$*"; }
info() { printf '%s\n' "$*"; }

backup() {
  local path="$1"
  if [ -e "$path" ]; then
    local bk="${path}.backup-${TS}"
    cp -R "$path" "$bk"
    log "backed up: $path → $bk"
  fi
}

require_kit_source() {
  if [ ! -d "$KIT_SOURCE" ]; then
    cat >&2 <<EOF
Error: kit mirror not found at $KIT_SOURCE.

To create the mirror, run setup.sh from the Yield repo root (or any repo
that already has the kit installed) with: bash tools/mirror-kit.sh
or manually: rsync -a --exclude='settings.local.json' \\
  --exclude='visual-baselines/' .claude/ $KIT_SOURCE/.claude/

Or export CLAUDE_KIT_SOURCE=<path/to/kit> and re-run.
EOF
    exit 1
  fi
}

# ---------- user-level install ----------

install_user() {
  info ""
  info "User-level install target: $HOME/.claude/"
  mkdir -p "$HOME/.claude"

  if [ ! -d "$KIT_SOURCE/user" ]; then
    echo "Error: $KIT_SOURCE/user/ is missing. Update your kit mirror." >&2
    exit 1
  fi

  for f in CLAUDE.md settings.json; do
    local src="$KIT_SOURCE/user/$f"
    local dst="$HOME/.claude/$f"

    if [ ! -e "$src" ]; then
      log "skip: $src not in mirror"
      continue
    fi

    if [ -e "$dst" ] && [ "$FORCE" -eq 0 ]; then
      log "kept existing: $dst (use --force to overwrite)"
      continue
    fi

    [ -e "$dst" ] && backup "$dst"
    cp "$src" "$dst"
    log "installed: $dst"
  done

  info ""
  info "User-level install complete. These rules apply to every Claude Code session you start."
}

# ---------- project-level install ----------

install_project_claude_dir() {
  mkdir -p .claude
  # Exclude Yield-specific rules — they're a template, not generic.
  rsync -a \
    --exclude='settings.local.json' \
    --exclude='visual-baselines/' \
    --exclude='rules/stack.md' \
    --exclude='rules/yield-conventions.md' \
    "$KIT_SOURCE/.claude/" .claude/
  chmod +x .claude/hooks/*.sh 2>/dev/null || true
  log "installed: .claude/ (commands, agents, hooks, settings, kit-discipline rules)"
}

install_project_top_level() {
  for f in MODEL_NOTES.md OPERATING_MANUAL.md .mcp.json; do
    local src="$KIT_SOURCE/$f"
    [ -e "$src" ] || continue

    if [ -e "$f" ] && [ "$FORCE" -eq 0 ]; then
      log "kept existing: $f (use --force to overwrite)"
      continue
    fi

    [ -e "$f" ] && backup "$f"
    cp "$src" "$f"
    log "installed: $f"
  done
}

install_project_claude_md() {
  local imports='<!-- Claude Code kit imports — keep above the project doc. -->

@.claude/rules/kit-discipline.md
@MODEL_NOTES.md

'

  if [ ! -e CLAUDE.md ]; then
    cat >CLAUDE.md <<EOF
${imports}# Project

<!-- Describe the project: what it does, who it's for, current stage. Keep under ~200 lines. -->

## Tech stack

<!-- Exact versions of framework, runtime, DB, etc. -->

## Development commands

<!-- install / dev / test / lint / build / deploy — exact strings so Claude uses yours not an invented one. -->

## Architecture

<!-- File-tree sketch + where the important logic lives. -->

## Code style

<!-- Link to tooling config (eslint, prettier, ruff, etc.) rather than restating rules. -->

## Testing strategy

<!-- What gets tested and what doesn't. -->

## Known pitfalls

<!-- Accumulated from actual corrections. One line each. -->

## Key files to read first

<!-- Short reading list for a fresh session. -->
EOF
    log "created: CLAUDE.md (minimal template)"
  elif ! grep -q '@.claude/rules/kit-discipline.md' CLAUDE.md; then
    backup CLAUDE.md
    printf '%s%s' "$imports" "$(cat CLAUDE.md)" >CLAUDE.md
    log "prepended kit imports to CLAUDE.md"
  else
    log "kept existing: CLAUDE.md (imports already present)"
  fi
}

install_project_gitignore() {
  local entries=(
    ".claude/settings.local.json"
    "CLAUDE.local.md"
    "HANDOFF.md"
    "*.backup-*"
    "evals/.cache/"
    "evals/results/"
  )

  touch .gitignore
  local added=0
  for entry in "${entries[@]}"; do
    if ! grep -qxF "$entry" .gitignore 2>/dev/null; then
      echo "$entry" >>.gitignore
      added=$((added + 1))
    fi
  done
  log ".gitignore: added $added kit entries (existing entries preserved)"
}

detect_stack() {
  local detected=()
  [ -f package.json ] && detected+=("node/typescript")
  [ -f pyproject.toml ] && detected+=("python/uv")
  { [ -f app.config.ts ] || [ -f app.config.js ] || [ -f app.json ]; } && detected+=("expo")
  [ -f Gemfile ] && detected+=("ruby")
  [ -f go.mod ] && detected+=("go")
  [ -f Cargo.toml ] && detected+=("rust")
  [ -f Dockerfile ] && detected+=("docker")

  info ""
  info "Stack detected:"
  if [ ${#detected[@]} -eq 0 ]; then
    log "(no manifest files found — greenfield?)"
  else
    for s in "${detected[@]}"; do
      log "$s"
    done
  fi
  info ""
  info "→ stack rules NOT auto-generated. Edit .claude/rules/stack.md"
  info "  to capture exact commands, conventions, gotchas for your stack."
}

gitleaks_check() {
  if command -v gitleaks >/dev/null 2>&1; then
    info ""
    info "Running gitleaks detect (may take a few seconds)..."
    if gitleaks detect --no-banner --redact 2>&1 | tail -5; then
      log "gitleaks: no secrets found"
    else
      log "gitleaks: found potential secrets — review the output above"
    fi
  else
    log "gitleaks not installed — skipping secret scan (brew install gitleaks)"
  fi
}

install_project() {
  info ""
  info "Project-level install target: $PWD"

  install_project_claude_dir
  install_project_top_level
  install_project_claude_md
  install_project_gitignore
  detect_stack
  gitleaks_check

  info ""
  info "✔ Kit installed."
  info ""
  info "Next steps:"
  log "1. Edit CLAUDE.md with your project overview, stack, commands."
  log "2. Create .claude/rules/stack.md with exact commands for your stack."
  log "3. Open Claude Code → /help to see commands, /agents to see subagents."
  log "4. Run /onboard for a project briefing."
  log "5. Read OPERATING_MANUAL.md for daily / weekly / monthly rhythm."
  info ""
  info "Mirror source: $KIT_SOURCE"
  if [ -f "$KIT_SOURCE/.mirror-source" ]; then
    info "Mirror metadata:"
    sed 's/^/  /' "$KIT_SOURCE/.mirror-source"
  fi
}

# ---------- entry point ----------

require_kit_source

case "$MODE" in
  user) install_user ;;
  project) install_project ;;
esac
