---
description: Write an Architecture Decision Record.
argument-hint: [decision title]
allowed-tools: Read, Write, Glob, Bash(ls docs/adr:*)
---

Create an ADR for: **$ARGUMENTS**.

Path: `docs/adr/NNNN-<kebab-slug>.md`. Auto-increment `NNNN` from the next integer after the highest existing ADR in `docs/adr/`. Create `docs/adr/` if missing.

Template:

```markdown
# NNNN. <Decision title>

- **Status**: Proposed | Accepted | Superseded by NNNN
- **Date**: YYYY-MM-DD
- **Deciders**: <names>

## Context

<What problem are we solving? What constraints, stakeholders, prior decisions?>

## Decision

<The decision, in imperative voice. One paragraph.>

## Consequences

### Positive

### Negative

### Neutral

## Alternatives considered

<What else we looked at and why we rejected it.>

## References

<Links to PRs, issues, prior ADRs, external docs.>
```

Keep the whole thing under one page. ADRs are for non-reversible decisions; reversible changes don't need one. If the decision affects patent-critical code, link to `PATENT_CLAIM_EVIDENCE.md` and flag which claims may be affected.
