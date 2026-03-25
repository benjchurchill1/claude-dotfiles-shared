# Pull Latest from GitHub

Safely pull the latest code from the remote repository, handling local changes, dependency updates, and build verification.

## Step 1: Check Current State

```bash
git status
git branch --show-current
```

- Note any uncommitted changes (staged or unstaged)
- Note any untracked files that might conflict
- Confirm which branch you're on

## Step 2: Stash Local Changes (if any)

If there are uncommitted changes:
```bash
git stash push -m "auto-stash before pull $(date +%Y%m%d-%H%M%S)"
```

If working directory is clean, skip this step.

## Step 3: Pull Latest

```bash
git pull origin main
```

If there are merge conflicts:
1. List conflicted files with `git diff --name-only --diff-filter=U`
2. Read each conflicted file and resolve conflicts
3. Stage resolved files with `git add`
4. Do NOT commit yet -- wait for verification

## Step 4: Pop Stash (if stashed in Step 2)

```bash
git stash pop
```

If stash pop has conflicts:
1. Resolve the conflicts in each file
2. Stage resolved files
3. Report which files had conflicts and what was resolved

## Step 5: Install Dependencies (if changed)

Check if dependency files changed in the pull:
```bash
git diff HEAD@{1} --name-only | grep -E "package(-lock)?\.json|pnpm-lock\.yaml|yarn\.lock"
```

If lockfile changed:
```bash
npm install   # or pnpm install / yarn install as appropriate
```

## Step 6: Build Verification

Run the project's build checks:
```bash
npm run type-check 2>/dev/null || npx tsc --noEmit 2>/dev/null
npm run build
```

If checks fail:
- Diagnose the error
- Report the issue clearly -- do NOT auto-fix without confirming the approach
- If it's a simple issue (missing import, type mismatch from upstream), fix it and re-run

## Step 7: Summary Report

Report the following:
- **Commits pulled**: number and summary of new commits
- **Files changed**: count from the pull
- **Stash**: whether changes were stashed and re-applied successfully
- **Dependencies**: whether install was needed
- **Build**: pass/fail status
- **Conflicts**: any that were resolved (and how)

```bash
git log HEAD@{1}..HEAD --oneline
```
