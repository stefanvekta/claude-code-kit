---
description: Walk critical UI flows in a real browser. Screenshots, console, network. Playwright MCP required.
argument-hint: [optional comma-separated flow list]
allowed-tools: Read, Grep, Glob, Bash(npm run dev:*), Bash(curl -s http://localhost:*), mcp__playwright__*
---

Delegate to the `visual-validator` subagent.

Flows: if `$ARGUMENTS` is provided, use that list (comma-separated). Otherwise walk the Yield default flow set (sign-in, onboarding, ledger, accounts detail, oracle).

Preconditions:

- Playwright MCP registered in `.mcp.json`. First invocation of this command may prompt to install browsers; that's normal.
- Dev server at `http://localhost:3000`. The subagent will start one if missing and shut it down when done.

If visual-validator returns `Overall: FAIL`, do not proceed to `/pr`. Diagnose the failures first.

Call this command as part of `/ship-it` whenever the diff touches `packages/web/src/app/**` or `packages/web/src/components/**`. For UI-only PRs, this is the one gate that stops the "looks fine on my machine" class of regression.
