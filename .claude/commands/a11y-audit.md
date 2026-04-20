---
description: WCAG 2.2 AA accessibility audit on the current diff.
allowed-tools: Read, Grep, Glob, Bash(npx axe:*), Bash(npx lighthouse:*)
---

Delegate to the `accessibility-auditor` subagent.

Check WCAG 2.2 AA:

- Semantic HTML — heading order, landmarks (`header`, `nav`, `main`, `aside`, `footer`), no `div` where `button` / `a` fits.
- Alt text on every image (empty `alt=""` for decorative only).
- Keyboard reachable — every interactive element on a visible focus path; no `tabindex` > 0.
- Focus visible — no `outline: none` without replacement; focus ring meets 3:1 contrast.
- Color contrast ≥4.5:1 for body text, ≥3:1 for large text and UI components.
- Form labels associated via `<label htmlFor>` or `aria-labelledby`.
- ARIA only when native semantics fail; no redundant ARIA.
- **WCAG 2.2 additions**: dragging alternatives (drag-to-reorder has keyboard equivalent), accessible auth (no CAPTCHA-only), redundant entry (don't re-ask info already provided), findable help.

If axe-core or Lighthouse is available (`npx axe` / `npx lighthouse`), run against the primary changed page at `http://localhost:3000`. Cite WCAG success criteria (e.g., "2.4.7 Focus Visible").

Report each finding with file:line, WCAG reference, severity, and minimal fix. **Do not modify files.**
