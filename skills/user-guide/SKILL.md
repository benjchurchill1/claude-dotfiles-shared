---
name: user-guide
description: >
  Generate clear, step-by-step instructions for non-technical users on how to use a feature
  in a web application. Reads the source code to understand the feature, then produces a
  friendly markdown guide with navigation paths, tips, and troubleshooting. Use when the user
  asks for user instructions, a how-to guide, end-user documentation, help docs, or wants to
  explain a feature to non-technical stakeholders.
---

# User Guide Generator

Generate non-technical user guides by reading source code and producing friendly markdown instructions.

## Workflow

1. **Identify the feature** - Ask the user which feature or page needs a guide if not specified
2. **Explore the code** - Read the relevant components, pages, and API routes to understand:
   - What the feature does (purpose and value)
   - How users navigate to it (routes, sidebar links, buttons)
   - What actions are available (buttons, forms, filters, toggles)
   - What data is displayed and how
   - Error states and edge cases users might hit
3. **Write the guide** - Follow the structure and writing rules in [references/guide-patterns.md](references/guide-patterns.md)
4. **Save the guide** - Write to a markdown file (default: `docs/guides/[feature-name]-guide.md`)

## Key Principles

- **Read the code first** - Never guess at UI behavior. Find the actual component to see button labels, form fields, and navigation.
- **Write for someone who has never seen the app** - Start with WHERE to find the feature, then WHAT it does, then HOW to use it.
- **Translate technical concepts** - Use the jargon translation table in the reference file.
- **Include screenshot placeholders** - Add `<!-- Screenshot: [description] -->` comments where visuals would help.
- **Keep guides focused** - One feature per guide. If a feature has sub-features, create separate guides and link between them.
