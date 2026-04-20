#!/usr/bin/env bash
# Notification hook: surface a reminder when Claude Code raises a context-related notification.
# Non-blocking. Echo only — no exit 2.

set -u

json="$(cat)"
msg="$(printf '%s' "$json" | jq -r '.message // .notification // ""' 2>/dev/null)"
type="$(printf '%s' "$json" | jq -r '.type // .event // ""' 2>/dev/null)"

# If the notification mentions context, remind the user about /checkpoint.
lower="$(printf '%s %s' "$msg" "$type" | tr '[:upper:]' '[:lower:]')"
case "$lower" in
  *context*|*compact*|*token*|*rot*)
    echo "Session health: context may be getting heavy. Consider /checkpoint to dump current state to HANDOFF.md, then /clear."
    ;;
esac

exit 0
