#!/usr/bin/env bash
# PreToolUse hook: block writes to env files and inline secrets.
# Exit 2 surfaces the stderr message back to Claude so it self-corrects.

set -eu

json="$(cat)"
file="$(printf '%s' "$json" | jq -r '.tool_input.file_path // ""')"
# Write tool uses .content; Edit/MultiEdit uses .new_string (or .edits[].new_string, checked below).
content="$(printf '%s' "$json" | jq -r '.tool_input.content // .tool_input.new_string // ""')"
edits_joined="$(printf '%s' "$json" | jq -r '[.tool_input.edits[]?.new_string // empty] | join("\n")')"
content="${content}
${edits_joined}"

# Block writes targeting env files.
case "$file" in
  */.env|*/.env.*|.env|.env.*)
    echo "BLOCKED: writing to $file is forbidden by block-secrets.sh. Propose a .env.example change instead and explain what key to add." >&2
    exit 2
    ;;
esac

# Block writes whose path is inside a secrets directory.
if printf '%s' "$file" | grep -qE '/(secrets|credentials|private-keys)/'; then
  echo "BLOCKED: $file is inside a secrets directory. Refusing." >&2
  exit 2
fi

# Inline secret patterns (Anthropic/OpenAI, AWS, GitHub PAT, private keys, GCP service accounts).
# NOTE: patterns intentionally require enough specificity to avoid matching regex sources in hook/test files.
if printf '%s' "$content" | grep -qE '(sk-ant-[A-Za-z0-9_-]{40,}|sk-[A-Za-z0-9]{40,}|AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|gho_[A-Za-z0-9]{36}|xox[baprs]-[A-Za-z0-9-]{20,}|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----)'; then
  echo "BLOCKED: content appears to contain a live secret (API key, token, or private key). Move it to .env and reference via process.env / os.environ." >&2
  exit 2
fi

exit 0
