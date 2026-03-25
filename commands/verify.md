# Verify Code Quality

Run all automated checks and provide a verification report.

## Detect Project Setup

First, identify the project's available checks:
```bash
cat package.json | grep -A 30 '"scripts"'
```

## Automated Checks

Run these checks in sequence (skip any that aren't available):

### 1. TypeScript Check
```bash
npm run type-check 2>/dev/null || npx tsc --noEmit
```

### 2. Lint Check
```bash
npm run lint
```

### 3. Build Check
```bash
npm run build
```

### 4. Test Check
```bash
npm test 2>/dev/null || echo "No test script found"
```

## Manual Review Checklist

After automated checks, review the following:

### Security
- [ ] No hardcoded secrets or API keys
- [ ] Protected routes use authentication checks
- [ ] User input is validated
- [ ] No SQL injection vulnerabilities
- [ ] Authorization: users can only access their own data

### Code Quality
- [ ] TypeScript types are properly defined (no `any` unless justified)
- [ ] Error handling is consistent
- [ ] Console logs are appropriate (debug only, no sensitive data)
- [ ] No unused imports or dead code

### Documentation
- [ ] Complex logic has comments
- [ ] API changes are documented
- [ ] CHANGELOG updated for significant changes

## Report Format

Generate a verification report:

```
## Verification Report

### Automated Checks
- TypeScript: PASS/FAIL
- Lint: PASS/FAIL
- Build: PASS/FAIL
- Tests: PASS/FAIL/SKIPPED

### Issues Found
- [List any issues]

### Recommendations
- [List any recommendations]

### Status: READY FOR PR / NEEDS FIXES
```
