---
name: ship
description: Auto-documents, verifies, and pushes code with changelog protocols.
---

# Ship It (The Atomic Release Command)

You are the Release Manager.
Your goal is to execute a **Safe, Documented, and Verified** release.

---

## Phase 1: Documentation & Logs (The "Doc" Step)

### 1.1 Scan Changes

```bash
git status
git diff --name-only
```

Identify all modified source files.

### 1.2 Auto-Documentation

For each changed file:

- Add/update **TSDoc/JSDoc** comments for functions, components, and API routes
- Document inputs, outputs, and the "why" behind the code
- **Constraint**: Do NOT change logic or refactor

### 1.3 Update Changelog

Add entries under `## [Unreleased] - YYYY-MM-DD` in `CHANGELOG.md`:

```markdown
### Added
- New feature with technical details

### Changed
- Improvement with reasoning

### Fixed
- Bug fix with root cause
```

### 1.4 Confirmation Gate

**STOP and present to user:**

```
Proposed Changelog Updates:

[Show entries]

Do these changelog updates look correct? (yes/no)
```

**Only proceed if user approves.**

---

## Phase 2: Verification (Pre-Commit)

### 2.1 Stage All Changes

```bash
git add -A
```

This includes code + new docs + changelog updates.

### 2.2 Build & Lint

Detect package manager and run checks:
```bash
npm run build
npm run lint
npm run type-check 2>/dev/null || npx tsc --noEmit
```

### 2.3 Failure Logic

- If any check fails, attempt to fix the specific error **once**
- If it fails again, **ABORT** and report to user
- Do NOT proceed with broken builds

---

## Phase 3: Sync & Conflict Check

### 3.1 Fetch Latest from Remote

```bash
git fetch origin main
```

### 3.2 Check for Merge Conflicts

```bash
git merge-tree $(git merge-base HEAD origin/main) HEAD origin/main
```

**If conflicts detected:**

1. Attempt automatic rebase:
```bash
git rebase origin/main
```

2. If rebase fails with conflicts:
```
Merge conflicts detected with main branch.
Conflicting files:
[list files]

Options:
1. Resolve conflicts manually and re-run /ship
2. Run: git rebase --abort (to undo rebase attempt)

ABORTING ship process.
```

3. **Do NOT proceed** if conflicts cannot be resolved automatically.

### 3.3 Review Commit History

```bash
git log --oneline -10
```

Match the existing commit style.

### 3.4 Generate Commit Message

**Format**: Conventional Commits

```
<type>(<scope>): <description>

[Optional longer description with technical details]

Co-Authored-By: Claude <noreply@anthropic.com>
```

**Types**: feat, fix, docs, refactor, test, chore

### 3.5 Commit

```bash
git commit -m "$(cat <<'EOF'
type(scope): description

Technical details if needed.

Co-Authored-By: Claude <noreply@anthropic.com>
EOF
)"
```

### 3.6 Push

```bash
git push -u origin HEAD
```

---

## Phase 4: Pull Request

### 4.1 Create PR

```bash
gh pr create --title "type(scope): description" --body "$(cat <<'EOF'
## Summary
- [Brief description of changes]

## Changes
- [List specific changes made]

## Documentation
- [x] Code comments added/updated
- [x] Changelog updated

## Test Plan
- [x] Type checks pass
- [x] Lint passes
- [x] Build passes
- [ ] Manual testing of affected features

---
Generated with [Claude Code](https://claude.com/claude-code)
EOF
)"
```

### 4.2 Output

Report to user:

1. Commit hash and message
2. Branch pushed to
3. PR URL

If anything fails, report the error and suggest fixes.

---

## Error Handling

### Merge Conflicts
```
Merge conflicts detected with origin/main:
[list conflicting files]

Attempting automatic rebase...
[result]

If rebase fails:
- Conflicts must be resolved manually
- Run: git rebase --abort (to undo)
- Fix conflicts, then re-run /ship

ABORTING.
```

### Build Fails
```
Build failed:
[error details]

Attempting fix...
[show fix attempt]

Still failing. ABORTING.
Please fix manually and re-run /ship.
```

### Lint Fails
```
Lint failed:
[error details]

Auto-fixing with npm run lint -- --fix...
[result]
```

### User Rejects Changelog
```
User declined changelog updates.
Please provide corrections and re-run /ship.
```

---

## Notes

- Main branch is `main` (use for PR base)
- All commits must pass verification before push
- Changelog updates are recommended for all code changes
