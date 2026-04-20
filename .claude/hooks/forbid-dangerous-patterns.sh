#!/usr/bin/env bash
# PreToolUse hook on Write/Edit/MultiEdit: refuse content that repeats known
# footguns promoted from advice to deterministic checks.
# Exit 2 with stderr message → Claude self-corrects.
#
# Each rule below is independent — remove, edit, or add as your project's
# pitfall ledger grows. Rule #1 (JSONB id-array joins) is Drizzle + Postgres
# shaped but applies to any project using JSONB arrays as foreign keys.
# Rule #2 is specific to Next.js 16's 'use cache' directive.

set -eu

json="$(cat)"
file="$(printf '%s' "$json" | jq -r '.tool_input.file_path // ""')"
content="$(printf '%s' "$json" | jq -r '.tool_input.content // .tool_input.new_string // ""')"
edits_joined="$(printf '%s' "$json" | jq -r '[.tool_input.edits[]?.new_string // empty] | join("\n")')"
content="${content}
${edits_joined}"

# Only scan source files — skip the hook's own source (otherwise the rules match themselves).
case "$file" in
  */.claude/hooks/*.sh|*/.claude/rules/*|*.md)
    exit 0
    ;;
esac

# 1. JSONB array joins: if your project stores id-arrays as JSONB (e.g.
#    jsonb("event_ids").$type<string[]>()), they're string[], not uuid[].
#    The `= ANY(col::uuid[])` pattern casts to a Postgres uuid array and
#    returns zero rows silently. Use `col::jsonb @> to_jsonb(id::text)`
#    or a helper like jsonbArrayContainsId(col, id).
if printf '%s' "$content" | grep -qE '=\s*ANY\s*\([^)]*::uuid\[\]'; then
  echo "BLOCKED: detected '= ANY(...::uuid[])' join. If you're joining against a JSONB id-array column, it's string[] in the DB — the uuid[] cast returns zero rows silently. Use: col::jsonb @> to_jsonb(id::text)" >&2
  exit 2
fi

# 2. 'use cache' + cookies()/headers() check. Weak local version (BSD grep
#    can't do multi-line PCRE); may over-match if the directive and the
#    dynamic API are in unrelated functions in the same file. The Semgrep
#    rule at .semgrep.yml is the authoritative CI check.
if printf '%s' "$content" | grep -qE "['\"]use cache['\"]" \
  && printf '%s' "$content" | grep -qE '(cookies|headers)[[:space:]]*\('; then
  echo "BLOCKED: file mentions 'use cache' and a dynamic API (cookies/headers). Next.js 16 forbids dynamic APIs inside cached functions. Move the call above the directive, switch to 'use cache: private', or split into separate files. Authoritative check: .semgrep.yml." >&2
  exit 2
fi

exit 0
