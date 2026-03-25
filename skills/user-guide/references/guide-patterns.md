# User Guide Patterns

## Structure Template

```markdown
# How to [Action] in [App/Feature Name]

## What this does
[1-2 sentence plain-English explanation of the feature's purpose and value]

## Before you start
- [Any prerequisites: login, permissions, data needed]

## Step-by-step

### 1. [First action]
[Simple instruction. One action per step.]

> **Where to find it:** [Navigation path, e.g. "Click **Dashboard** in the left sidebar"]

### 2. [Next action]
[Instruction]

> **Tip:** [Helpful context if needed]

## Common questions

**Q: [Anticipated question]**
A: [Clear answer]

## Troubleshooting

| Problem | Solution |
|---------|----------|
| [Issue] | [Fix] |
```

## Writing Rules

1. **One action per step** - Never combine "Click X and then enter Y" into one step
2. **Bold UI elements** - Use **bold** for button labels, menu items, field names
3. **Use "you" not "the user"** - Direct address feels friendlier
4. **Avoid jargon** - Say "list" not "array", "save" not "persist", "page" not "route"
5. **Include navigation** - Always tell users WHERE to find things before WHAT to do
6. **Number steps** - Use numbered lists for sequential actions, bullets for options
7. **Add tips sparingly** - Only when genuinely helpful, not for every step
8. **Screenshot placeholders** - Add `<!-- Screenshot: [description] -->` where a screenshot would help
9. **Keep it short** - If a guide exceeds 15 steps, split into separate guides

## Jargon Translation Table

| Technical term | Plain English |
|----------------|---------------|
| API | connection / integration |
| authenticate | log in / sign in |
| cache | stored copy |
| CRUD | create, view, edit, delete |
| deploy | publish / go live |
| endpoint | page address |
| filter / query | search / narrow down |
| modal / dialog | pop-up window |
| navigate | go to |
| pagination | page numbers / next page |
| payload | data |
| render | show / display |
| state | current settings / what's selected |
| sync | update / refresh |
| toggle | switch on/off |
| validate | check |
| webhook | automatic notification |
