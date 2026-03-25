# Research Topic

Research a topic using parallel searches across the codebase and documentation.

## Input

$ARGUMENTS - Topic or question to research

## Research Areas

### 1. Codebase Search

Search for relevant patterns and implementations:

```bash
# Search source code for keywords
grep -r "keyword" --include="*.ts" --include="*.tsx" src/ app/ lib/ 2>/dev/null

# Search configuration files
grep -r "keyword" --include="*.json" --include="*.yaml" --include="*.toml" . 2>/dev/null

# Search test files for usage patterns
grep -r "keyword" --include="*.test.*" --include="*.spec.*" 2>/dev/null
```

### 2. Documentation Search

Check existing documentation:
- README files
- `docs/` directory
- Inline code comments
- CHANGELOG files

### 3. Configuration Search

Check configuration files:
- `package.json` for dependencies and scripts
- `tsconfig.json` for TypeScript settings
- `.env.example` for environment variables
- CI/CD configuration files

### 4. External Research (if needed)

For topics requiring external knowledge:
- Search web for best practices
- Check framework documentation via Context7 MCP
- Look for security considerations

## Research Report

Generate a comprehensive research document:

```markdown
# Research: [Topic]

## Summary
[Brief answer to the research question]

## Findings

### Existing Implementation
[What already exists in the codebase]

**Relevant Files:**
- `path/to/file.ts:LINE` - Description
- ...

### Patterns Used
[Code patterns found]

```typescript
// Example code snippet
```

### Documentation Found
[Relevant documentation]

### External Resources
[If applicable, external references]

## Recommendations

Based on research:
1. [Recommendation 1]
2. [Recommendation 2]

## Questions Remaining
- [Any unanswered questions]

## Related Files
| File | Purpose |
|------|---------|
| `path/to/file` | Description |
```

## Output

Provide:
1. Direct answer to the research question
2. Relevant code locations with line numbers
3. Recommendations for implementation
4. Any gaps in existing functionality
