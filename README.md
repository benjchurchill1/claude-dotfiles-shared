# Claude Code Dotfiles

A shareable, generic configuration for [Claude Code](https://claude.ai/code) that works with any TypeScript/JavaScript project.

Includes **11 specialist agents**, **11 slash commands**, **24 skills**, and a plugin-enabled settings file -- all framework-agnostic.

## Quick Start

```bash
git clone https://github.com/YOUR_USERNAME/claude-dotfiles.git ~/claude-dotfiles
cd ~/claude-dotfiles
bash setup.sh
```

The setup script symlinks `agents/`, `commands/`, `skills/`, and `settings.json` into `~/.claude/`. Existing files are backed up automatically.

## What's Included

### Agents (11)

Specialist agents you can invoke with the Agent tool or that Claude uses automatically:

| Agent | Purpose |
|-------|---------|
| `orchestrator` | Autonomous goal decomposition with safety boundaries |
| `code-reviewer` | Structured code review with checklist |
| `verifier` | Runs type-check, lint, build, and static analysis |
| `bugfix-validator` | Validates bug fixes before commit (APPROVED/NEEDS REVISION/REJECTED) |
| `tdd-developer` | Red-Green-Refactor TDD methodology |
| `react-frontend-expert` | React components, hooks, state, performance |
| `requirements-to-tests` | Converts requirements into executable test suites |
| `code-documenter` | Generates inline, technical, and user documentation |
| `code-simplifier` | Identifies complexity and suggests refactors |
| `doc` | Documentation + changelog generation |
| `ticket-refiner` | Refines tickets with acceptance criteria from designs |

### Commands (11)

Slash commands you can run with `/command-name`:

| Command | Purpose |
|---------|---------|
| `/auto-solve` | Autonomous goal solver with agent orchestration |
| `/ship` | Document, verify, commit, push, and create PR in one flow |
| `/commit-push-pr` | Stage, commit, push, and open a PR |
| `/verify` | Run all automated quality checks |
| `/fix-issue` | Analyze and fix a GitHub issue end-to-end |
| `/gh-feature-request` | Implement feature requests from GitHub issues |
| `/plan` | Create a structured implementation plan |
| `/pull` | Safely pull latest with stash, deps, and build verification |
| `/research` | Research a topic across codebase and web |
| `/context-gen` | Generate PRD, architecture, decisions, and feature tracker |
| `/level-up` | Assess your Claude Code mastery level (0-10) |

### Skills (24)

Deep-knowledge skill packs organized by domain:

- **React/Next.js**: Vercel React best practices, composition patterns, React Native
- **Documents**: PDF, DOCX, PPTX, XLSX creation and manipulation
- **Design**: Frontend design, canvas design, algorithmic art, brand guidelines, themes
- **Testing**: Playwright CLI, webapp testing
- **Building**: MCP server builder, skill creator
- **Other**: Web artifacts builder, Slack GIF creator, doc co-authoring, internal comms

### Plugins Enabled

- `document-skills` -- DOCX, PPTX, XLSX, PDF workflows
- `example-skills` -- Anthropic's example skill pack
- `superpowers` -- Brainstorming, TDD, debugging, verification workflows
- `frontend-design` -- Production-grade frontend interfaces

## Configuration

### `settings.json`

Controls permissions, plugins, and environment variables. The default ships with no permissions pre-granted -- you'll be prompted as needed and can add permanent allows over time.

### `.claude/settings.local.json`

Configures which MCP servers from your `.mcp.json` are enabled. Default includes:
- `playwright` -- Browser automation
- `context7` -- Library documentation lookup
- `github` -- GitHub API
- `sequential-thinking` -- Structured reasoning

### Adding Your Own MCP Servers

MCP servers are configured per-machine in `~/.claude.json` (not in this repo, since they contain auth tokens and local paths). See the [Claude Code MCP docs](https://docs.anthropic.com/en/docs/claude-code/mcp) for setup.

## Multi-Machine Sync

Already have agents/commands/skills on another machine? Merge them into this repo:

```bash
cd ~/claude-dotfiles
bash setup.sh --merge
git add -A && git commit -m "Merge config from $(hostname)"
git push
```

This copies any files in `~/.claude/{agents,commands,skills}/` that don't exist in the repo.

## Customization

### Add project-specific patterns

Create a `CLAUDE.md` in your project root with project-specific instructions. The agents and commands in this repo are designed to be generic -- project context comes from `CLAUDE.md` files, not from agent definitions.

### Add new agents

Drop a `.md` file in `agents/` following the frontmatter format:

```yaml
---
name: my-agent
description: What this agent does and when to use it
model: sonnet  # or opus, haiku
color: blue
---

Your agent instructions here...
```

### Add new commands

Drop a `.md` file in `commands/`:

```yaml
---
description: What this command does
---

# Command Name

Instructions for the command...
```

## What's NOT Included

This repo intentionally excludes:

- **Project-specific patterns** -- Put these in your project's `CLAUDE.md`
- **MCP server configs** -- Auth tokens differ per machine (`~/.claude.json`)
- **Memory files** -- Personal context that builds up over time
- **API keys or secrets** -- Never commit these

## License

MIT
