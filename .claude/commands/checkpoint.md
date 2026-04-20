---
description: Dump current session state to HANDOFF.md, then suggest /clear.
allowed-tools: Read, Write, Grep, Glob, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git branch:*), Bash(date:*)
---

Write `HANDOFF.md` at the repo root with the current session's state. The next session's `/onboard` reads this file first.

Gather:

- `!date`
- `!git rev-parse --abbrev-ref HEAD`
- `!git status --short`
- `!git log -10 --oneline`
- `!git log main...HEAD --oneline 2>/dev/null`
- Current TodoWrite state (from this session's task list, if any).

Write `HANDOFF.md` using this structure:

```markdown
# Session handoff — <YYYY-MM-DD HH:MM>

## Goal

<One sentence: what are we trying to accomplish?>

## Status

- Branch: `<branch>`
- Ahead of main: `<N>` commits
- Dirty files: `<M>` (see below)

## What's done

- <bullet per completed chunk, newest last>

## What's pending

- <bullet per pending chunk, in rough priority order>

## On disk vs committed

- Committed: <list of logical groups already in git>
- Uncommitted / staged: <list of modified or staged files>
- Untracked: <list>

## Next session should read first

1. `HANDOFF.md` (this file)
2. <other files in priority order>

## Open questions

- <question the user needs to answer before we continue>

## Context / notes

<Anything non-obvious that a fresh session needs. The exact command we were about to run. The dead-end we ruled out. The decision we paused on.>
```

After writing, suggest the user run `/clear` and then `/onboard` to resume in a fresh context. **Do not run `/clear` yourself** — that's the user's call.

`HANDOFF.md` is gitignored (per the kit's `.gitignore` additions). It's per-session, not shared.
