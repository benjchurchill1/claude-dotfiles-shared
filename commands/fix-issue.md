# Fix GitHub Issue

Analyze a GitHub issue and implement a fix.

## Input

$ARGUMENTS - GitHub issue number or URL

## Steps

### 1. Fetch Issue Details

```bash
gh issue view [ISSUE_NUMBER]
```

Parse:
- Issue title
- Issue body (description)
- Labels
- Assignees
- Comments

### 2. Analyze the Issue

Determine:
- **Type**: Bug fix, feature request, documentation, etc.
- **Area affected**: Which part of the codebase
- **Severity**: Critical, high, medium, low
- **Complexity**: Simple, moderate, complex

### 3. Search Codebase

Based on the issue, search for relevant files:

```bash
# Search for related code using keywords from the issue
grep -r "keyword" --include="*.ts" --include="*.tsx" src/ app/ lib/ 2>/dev/null
```

### 4. Create Fix Plan

```markdown
## Fix Plan for Issue #[NUMBER]

### Issue Summary
[Brief description]

### Root Cause
[What's causing the issue]

### Proposed Fix
[How to fix it]

### Files to Modify
- `path/to/file.ts` - [what changes]

### Testing
- [ ] Reproduce the issue
- [ ] Apply fix
- [ ] Verify fix resolves issue
- [ ] Check for regressions

### Risks
[Any potential side effects]
```

### 5. Implement Fix

1. Create a branch:
```bash
git checkout -b fix/issue-[NUMBER]-brief-description
```

2. Make changes following project patterns

3. Run verification:
```bash
npm run type-check 2>/dev/null || npx tsc --noEmit
npm run lint
npm run build
```

### 6. Create PR

After implementing:

```bash
gh pr create --title "fix: [brief description] (closes #[NUMBER])" --body "$(cat <<'EOF'
## Summary
Fixes #[NUMBER]

## Changes
- [List changes]

## Root Cause
[What was causing the issue]

## Solution
[How the fix works]

## Test Plan
- [ ] Reproduced issue before fix
- [ ] Verified fix resolves issue
- [ ] Type checks pass
- [ ] Lint passes
- [ ] Build passes

---
Generated with Claude Code
EOF
)"
```

### 7. Update Issue

Add a comment to the issue:
```bash
gh issue comment [NUMBER] --body "Fix implemented in PR #[PR_NUMBER]"
```

## Output

Report:
1. Issue analysis
2. Fix plan
3. Implementation summary
4. PR link
