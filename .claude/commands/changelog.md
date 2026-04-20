---
description: Update CHANGELOG.md with entries since the last tag.
allowed-tools: Read, Edit, Write, Bash(git tag:*), Bash(git log:*), Glob
---

Update `CHANGELOG.md` in the repo root with entries since the last version tag. Create the file if missing using the Keep-a-Changelog format.

1. `!git describe --tags --abbrev=0 2>/dev/null || echo "no tags"` — find the last tag.
2. `!git log <last-tag>..HEAD --oneline` — collect commits.
3. Group commits by conventional-commits type:
   - `feat` → **Added**
   - `fix` → **Fixed**
   - `perf`, `refactor` → **Changed**
   - `security` → **Security**
   - `revert` → **Removed**
   - Drop `docs`, `style`, `chore`, `test` (unless they have a user-visible impact).
4. Use the short subject line; reformat for the reader, not the committer.
5. Place the new section under `## [Unreleased]`. Do **not** bump the version — the user decides.

If no CHANGELOG.md exists, create one with this skeleton:

```markdown
# Changelog

All notable changes to Yield are documented here. Format: [Keep a Changelog](https://keepachangelog.com/).

## [Unreleased]

### Added

### Changed

### Fixed

### Security
```
