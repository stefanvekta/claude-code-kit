# Visual baselines

Screenshots captured by `visual-validator` for regression comparison.

## Layout

```
.claude/visual-baselines/
  <flow>/
    00-entry.png
    01-<step>.png
    …
```

Flows default to: `sign-in`, `onboarding`, `ledger-dashboard`, `accounts-detail`, `oracle`.

## How baselines get committed

First successful `/validate-visual` run creates the `.png` files here. Commit them under `feat(kit): visual baselines for <flow>`. Subsequent runs diff against them and flag any changed file.

When a baseline diff is intentional (design change, copy update), delete the old `.png` and re-run `/validate-visual` to capture the new one. Commit the replacement in the same PR as the source change.

## Not committed

Baselines are meant to be committed so CI has a canonical reference. But note: large `.png` files bloat the repo — if this directory ever crosses ~50 files, consider migrating to `git lfs` or an external blob store.
