# Generate Project Context Documents

Generate the four core documentation files for a project by analyzing the existing codebase.

## Input

$ARGUMENTS - Optional: brief description of the project, or leave blank to auto-detect from the codebase

## Instructions

You are generating structured project context documents for an existing codebase. These documents will be referenced in all future sessions.

### Step 1: Analyze the Codebase

Before generating anything, explore the project:
- Read `package.json` (or equivalent) for project name, dependencies, scripts
- Scan the file/folder structure to understand architecture
- Read key config files (vite.config, tsconfig, .env.example, etc.)
- Read 3-5 core source files to understand patterns, data models, and conventions
- Check for existing documentation (README, docs/, etc.)
- Identify the tech stack, frameworks, and key libraries

### Step 2: Create `docs/` Directory

```bash
mkdir -p docs
```

### Step 3: Generate Four Documents

Create all four files based on what you discovered in the codebase:

#### `docs/PRD.md` -- Product Requirements Document
- Project overview and goals (inferred from code and any existing docs)
- Target users and use cases
- Functional requirements broken into numbered items (FR-01, FR-02, etc.)
- Non-functional requirements (performance, security, accessibility)
- Scope boundaries (what is in scope vs out of scope for current state)
- Success metrics

#### `docs/architecture.md` -- Architecture Document
- System architecture overview with text-based component diagram
- Tech stack listing (runtime, framework, database, auth, testing)
- Data models and schemas (extracted from actual code)
- File/folder structure (actual layout, not hypothetical)
- API endpoints and contracts (if applicable)
- Third-party integrations
- Infrastructure and deployment notes

#### `docs/decision.md` -- Decision Log
For each architectural or technical decision you can infer from the codebase:
- Decision title
- Context (why this decision was likely needed)
- Options that were likely considered
- Decision made and rationale
- Consequences and trade-offs

Mark inferred decisions clearly. This document should be updated throughout the project lifecycle.

#### `docs/features.json` -- Feature Tracker
Use this exact JSON schema:

```json
{
  "features": [
    {
      "id": "F001",
      "name": "Feature name",
      "description": "What this feature does",
      "priority": "critical|high|medium|low",
      "dependencies": [],
      "acceptance_criteria": [
        "Criterion 1",
        "Criterion 2"
      ],
      "passes": false,
      "notes": ""
    }
  ]
}
```

- Include ALL features identified from the codebase and PRD
- Set `passes` to `true` for features that appear fully implemented and working
- Set `passes` to `false` for features that are partial, broken, or not yet started
- Order features by dependency (features with no dependencies first)

### Step 4: Present Summary

After generating all four documents, present a summary:
- Number of functional requirements identified
- Number of features tracked
- Features marked as passing vs not passing
- Any gaps or areas that need user clarification

Ask the user to review and refine the documents before proceeding with any implementation work.

## Output

Four files in `docs/`: PRD.md, architecture.md, decision.md, features.json -- all populated from the actual codebase.
