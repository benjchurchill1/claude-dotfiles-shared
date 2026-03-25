# GitHub Feature Request Handler

Implements GitHub feature requests from issue to completion.

## Input

$ARGUMENTS - One or more GitHub issue numbers (e.g., `384` or `384 385 386`)

## Workflow

1. Fetch issue(s) from GitHub
2. Detect existing implementations (duplicates)
3. Create implementation plan (EnterPlanMode)
4. Await user approval
5. Implement the feature
6. Ship changes and create PR
7. Comment on issue and close

---

## Phase 1: Issue Fetching

For each issue number:

```bash
gh issue view [NUMBER] --json title,body,labels,comments,state,author
```

**Extract:**
- Title: Feature summary
- Body: Requirements and acceptance criteria
- Labels: Priority, area, feature type
- Comments: Additional context
- State: Must be open

**Validation:**
- Skip closed issues (report and continue)
- Warn if labels suggest bug report (not feature)

---

## Phase 2: Duplicate Detection

Before implementing, verify the feature does not already exist.

### 2.1 Extract Keywords

From issue title and body, identify:
- Feature names (e.g., "dark mode", "export to PDF")
- UI elements (e.g., "toggle", "button", "modal")
- Technical terms (e.g., "API endpoint", "webhook")

### 2.2 Search Codebase

```bash
grep -ri "FeatureKeyword" src/ app/ lib/ components/ --include="*.ts" --include="*.tsx" 2>/dev/null
```

### 2.3 Present Findings

**If potential duplicate found:**
```
Potential existing implementation for Issue #[NUMBER]:

Location: [file path]
Code: [relevant snippet]

Options:
1. Not a duplicate - proceed with implementation
2. Close as duplicate
3. Treat as enhancement to existing feature

Your choice:
```

**If no duplicate:**
```
No existing implementation found. Proceeding to planning...
```

---

## Phase 3: Implementation Planning

### 3.1 Analyze Requirements

From the issue, extract:
- Functional requirements (what it must do)
- Non-functional requirements (performance, security)
- Acceptance criteria (how to verify)

### 3.2 Generate Plan

```markdown
## Implementation Plan: Issue #[NUMBER] - [TITLE]

### Summary
[One paragraph description]

### Requirements
- [Requirement 1]
- [Requirement 2]

### Files to Create
- `path/to/new.ts` - [purpose]

### Files to Modify
- `path/to/existing.ts` - [changes]

### Implementation Steps
1. [Step 1]
2. [Step 2]

### Testing Plan
- [ ] [Test case 1]
- [ ] [Test case 2]
```

### 3.3 Approval Gate

**STOP and present:**
```
Implementation Plan for Issue #[NUMBER]

[Plan summary]

Ready to implement?
- yes: Proceed
- no: Revise plan
- skip: Skip this issue (batch mode)
- abort: Cancel operation
```

**Only proceed with explicit approval.**

---

## Phase 4: Implementation

### 4.1 Create Branch

```bash
git checkout -b feat/issue-[NUMBER]-[brief-description]
```

### 4.2 Execute Plan

Follow implementation steps from the plan.

### 4.3 Progress Updates

```
Implementing Issue #[NUMBER]
- [x] Created types
- [x] Added API endpoint
- [ ] Building UI component...
```

---

## Phase 5: Verification & Shipping

### 5.1 Verify

```bash
npm run type-check 2>/dev/null || npx tsc --noEmit
npm run lint
npm run build
```

### 5.2 Commit

```bash
git add -A
git commit -m "$(cat <<'EOF'
feat(scope): [description] (closes #[NUMBER])

Implements feature requested in #[NUMBER].

[Technical summary]

Co-Authored-By: Claude <noreply@anthropic.com>
EOF
)"
```

### 5.3 Push & Create PR

```bash
git push -u origin HEAD
gh pr create --title "feat(scope): [description] (closes #[NUMBER])" --body "$(cat <<'EOF'
## Summary
Implements #[NUMBER] - [Title]

## Changes
- [Change list]

## Test Plan
- [ ] Type checks pass
- [ ] Lint passes
- [ ] Build passes
- [ ] Manual testing

Closes #[NUMBER]

---
Generated with Claude Code
EOF
)"
```

---

## Phase 6: Issue Closure

### 6.1 Comment

```bash
gh issue comment [NUMBER] --body "$(cat <<'EOF'
## Feature Implemented

PR #[PR_NUMBER] implements this feature.

### What was built
[Brief description]

### How to test
1. [Step 1]
2. [Step 2]

---
Generated with Claude Code
EOF
)"
```

### 6.2 Close

```bash
gh issue close [NUMBER] --comment "Implemented in PR #[PR_NUMBER]"
```

---

## Batch Processing

When multiple issues provided:

1. Process sequentially
2. Allow per-issue skip
3. Summary at end:

```
## Batch Complete

| Issue | Title | Status | PR |
|-------|-------|--------|-----|
| #384 | Dark mode | Implemented | #401 |
| #385 | CSV export | Implemented | #402 |
| #386 | Avatars | Skipped | - |

Total: 2 implemented, 1 skipped
```

---

## Error Handling

### Issue Not Found
```
Issue #[NUMBER] not found. Verify number and repository access.
```

### Auth Failure
```
GitHub authentication failed. Run: gh auth status
```

### Build Failure
```
Build failed:
[Error]

Options:
1. Attempt fix
2. Investigate manually
3. Abort and continue batch
```
