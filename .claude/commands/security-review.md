---
description: OWASP Top 10 2025 + LLM Top 10 check on recent changes. Read-only.
allowed-tools: Read, Grep, Glob, Bash(git diff:*), Bash(git log:*)
---

Review recent changes against OWASP Top 10 2025 and OWASP LLM Top 10 2025. Read-only.

Delegate to the `security-reviewer` subagent. The subagent must explicitly confirm each of these is true for the diff, or flag a finding:

1. **Broken Access Control** — authorization check on every new/modified endpoint (JWT scope or API key scope + RLS if touching DB).
2. **Security Misconfiguration** — CORS not `*` on authenticated routes; security headers intact; nothing moved out of middleware.
3. **Supply Chain** — any new dependency is real, has real weekly downloads, recent publish, known maintainer (defends against slopsquatting).
4. **Cryptographic Failures** — no hand-rolled crypto; no MD5/SHA1 for security-critical hashing; no plaintext secrets.
5. **Injection** — parameterized SQL only; no `sql.raw()` with user input; Drizzle `eq/and/or` used; no `innerHTML` without DOMPurify; no `dangerouslySetInnerHTML` without sanitization.
6. **Insecure Design** — rate limiting on auth + LLM + email + ingest endpoints; idempotency on money/email/side-effect endpoints.
7. **Auth Failures** — JWT HS256 with HTTP-only+Secure+SameSite=Lax; no `localStorage` for tokens; CSRF token on all mutations.
8. **Software / Data Integrity Failures** — no `--no-verify`; no skipping commit hooks; package integrity checked.
9. **Logging / Monitoring** — no secrets in logs; PII stripped; request ID propagated.
10. **Server-Side Request Forgery** — outbound URLs validated against allowlist; `AbortSignal.timeout()` on every fetch.

**OWASP LLM additions:**

- LLM system prompt contains no secrets.
- LLM tool call inputs validated with Zod.
- Human approval required for irreversible LLM-initiated actions (spend, email send, deploy).
- Prompt injection defense: user input never concatenated raw into system prompt.

For every finding: file:line, severity, minimal fix. End with GO / REVISE / BLOCK.
