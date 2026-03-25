# Plan Implementation

Enter planning mode for a complex feature or change.

## Input

$ARGUMENTS - Description of the feature or change to plan

## Planning Steps

### 1. Understand Requirements
- Parse the feature description
- Identify the area of the codebase affected
- List functional requirements
- List non-functional requirements (performance, security)

### 2. Research Existing Code

Read relevant existing files to understand patterns:

- Check for existing type definitions and data models
- Check for similar functionality already implemented
- Check for API route patterns
- Check for component patterns
- Check for database/migration patterns

### 3. Design Approach

Create a detailed implementation plan:

```markdown
## Implementation Plan: [Feature Name]

### Overview
[Brief description of what we're building]

### Files to Create
- `path/to/new/file.ts` - Description
- ...

### Files to Modify
- `path/to/existing/file.ts` - What changes
- ...

### Database Changes (if any)
- New table: [name]
- New columns: [table.column]
- Migration file: [path]

### API Changes (if any)
- New endpoint: `POST /api/[path]`
- Modified endpoint: `GET /api/[path]`

### Type Definitions
```typescript
export interface NewType {
  // ...
}
```

### Implementation Order
1. Step one
2. Step two
3. ...

### Testing Plan
- Unit tests for: [functions]
- Integration tests for: [APIs]
- Manual testing: [scenarios]

### Risks & Considerations
- [Any potential issues or edge cases]
```

### 4. Get Confirmation

Present the plan and ask for confirmation before implementing.

## Output

A structured implementation plan ready for review and approval.
