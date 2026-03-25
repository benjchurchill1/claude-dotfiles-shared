# Commit, Push, and Create PR

Commit changes, push to remote, and create a pull request for this branch.

## Pre-commit Checks

First, run verification to ensure code quality. Detect available scripts from `package.json`:

```bash
# Run whichever checks are available
npm run type-check 2>/dev/null || npx tsc --noEmit 2>/dev/null || true
npm run lint 2>/dev/null || true
```

If either fails, fix the issues before proceeding.

## Sync with Remote & Conflict Check

**CRITICAL**: Before committing, ensure your branch is up-to-date with the base branch.

### Fetch Latest
```bash
git fetch origin main
```

### Check for Conflicts
```bash
git merge-tree $(git merge-base HEAD origin/main) HEAD origin/main
```

### If Conflicts Detected

1. Attempt automatic rebase:
```bash
git rebase origin/main
```

2. If rebase succeeds: Continue to commit phase.

3. If rebase fails with conflicts:
```
Merge conflicts detected with main branch.
Conflicting files:
[list files from git status]

To resolve:
1. Fix conflicts in each file
2. Run: git add <resolved-files>
3. Run: git rebase --continue
4. Re-run /commit-push-pr

To abort:
- Run: git rebase --abort

ABORTING - resolve conflicts first.
```

**Do NOT proceed with unresolved conflicts.**

## Commit

1. Check `git status` to see what files changed
2. Check `git diff --staged` for staged changes (if any)
3. Review recent commits with `git log --oneline -10` to match commit style

Generate a conventional commit message:
- `feat:` New feature
- `fix:` Bug fix
- `docs:` Documentation changes
- `refactor:` Code refactoring
- `test:` Adding tests
- `chore:` Maintenance tasks

Commit message format:
```
type(scope): brief description

Longer description if needed.

Co-Authored-By: Claude <noreply@anthropic.com>
```

Stage and commit:
```bash
git add -A
git commit -m "$(cat <<'EOF'
type(scope): description

Co-Authored-By: Claude <noreply@anthropic.com>
EOF
)"
```

## Push

Push to remote (create branch if needed):
```bash
git push -u origin HEAD
```

## Create PR

Create a pull request using GitHub CLI:

```bash
gh pr create --title "type(scope): description" --body "$(cat <<'EOF'
## Summary
- Brief description of changes

## Changes
- List of specific changes made

## Test Plan
- [ ] Type checks pass
- [ ] Lint passes
- [ ] Build passes
- [ ] Manual testing of affected features

---
Generated with Claude Code
EOF
)"
```

## Output

Report:
1. Commit hash and message
2. Branch pushed to
3. PR URL

If anything fails, report the error and suggest fixes.

## Error Handling

### Merge Conflicts
```
Merge conflicts detected with origin/main:
[list conflicting files]

Attempting automatic rebase...
[result]

If rebase fails:
- Run: git rebase --abort
- Resolve conflicts manually
- Re-run /commit-push-pr

ABORTING.
```

### Push Rejected
```
Push rejected (remote has newer commits):

Fetching and rebasing...
git fetch origin main
git rebase origin/main

[If conflicts arise, follow conflict resolution steps above]
```

### Pre-commit Check Failures
```
Pre-commit checks failed:
[error details]

Fix the issues and re-run /commit-push-pr.
```
