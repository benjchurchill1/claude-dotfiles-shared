---
description: Assess your organization's Claude Code maturity (L0-L5) and get an org-level roadmap to the next stage
---

# Enterprise Level Up

The 6 Levels of Enterprise Claude Code maturity. Scans your GitHub org, determines where the organization actually is (vs. where leadership thinks it is), and produces a board-readable roadmap.

This is NOT the individual `/level-up` skill (which scans your laptop). This is org-level diagnosis: how mature is your *organization* at Claude Code adoption, not how mature is *your personal setup*.

L0 is "shadow use, no formal strategy." L5 is "industrialised autonomy with humans moved up the value chain." The Trust Bend lives between L2 and L3 — most enterprises stall there and self-report L3 when they're actually L2.

**Usage:**
- `/enterprise-level-up` — Full flow: scan, assess, roadmap, dashboard
- `/enterprise-level-up --assess` — Just show current level
- `/enterprise-level-up --org <name>` — Scan a specific org (default: prompt user)

---

## How It Works

```
Org Scan (gh API) → Calibration Questions → Placement → Roadmap → Dashboard
       ↓                    ↓                   ↓          ↓          ↓
   Phase 1              Phase 2              Phase 3    Phase 4    Phase 5
   (automatic)          (3 questions)        (L0-L5)    (next L)   (HTML out)
```

Designed to be run quarterly. As the org matures, the assessment updates.

---

## The 6 Levels of Enterprise Claude Code

| Level | Name | What It Means |
|-------|------|---------------|
| 0 | Shadow Use | No formal strategy. Engineers paste code into ChatGPT on personal accounts. IP leaks, no audit, no measurement. Most enterprises think they're past this. They aren't. |
| 1 | Sanctioned Use | Licensed tooling, SSO, DLP, basic acceptable-use policy. Engineers get individual productivity gains. Leadership cannot tell you whether it's working. There is no shared infrastructure beyond seat licenses. |
| 2 | Pair-Programming at Scale | Internal enablement, prompt libraries, governance committee, attempts at measurement. Real but capped — every team reinvents skills, evals, and review patterns from scratch. |
| 3 | Bounded Autonomy | Tiger teams running structured evals on real tickets. Agents allowed end-to-end on scoped, low-risk work. Audit, skills, and MCP infrastructure starts to centralise. The Trust Bend is being deliberately crossed. This is where the most progressive enterprises sit in 2026. |
| 4 | Governed Autonomy | Agents drive end-to-end across multiple domains including customer-facing work. Humans review at controlled checkpoints (architecture, security, regulated change), not every diff. Skills, MCPs, evals, audit logs, and escalation paths are versioned, owned, and centrally maintained. The realistic destination for most regulated enterprises. |
| 5 | Industrialised Autonomy | Specs to shipped, audited, deployed code with minimal human touch on individual changes. Humans moved up the value chain: product strategy, architecture, governance, customer interface, and the design of the system that produces software. The "Dark Factory" reframed — lights illuminating different work. |

**The Trust Bend:** Most enterprises stall between L2 and L3. The bend isn't crossed by individual adoption — it's crossed by shared infrastructure (central skills registry, eval harness, on-call ownership of AI tooling). An org with 80% adoption but no central skills repo is L2, not L3.

---

## Phase 1: Org Scan

### Step 1.1: Establish the scan target

Ask the user which GitHub org to scan. If `--org <name>` was passed, use that.

```bash
# Confirm gh auth and target org
gh auth status
gh api user/orgs --jq '.[].login'
```

If the user has multiple authenticated accounts, ask which one to use (e.g. work vs. personal). Switch with `gh auth switch --user <name>` if needed.

### Step 1.2: Scan signals via gh API

Run these queries. **Be aware of code search rate limits (30 req/min)** — pace yourself; aggregate results before making more calls.

```bash
ORG="<target-org>"

# 1. Total repo count (denominator for adoption %)
TOTAL_REPOS=$(gh api "search/repositories?q=org:$ORG&per_page=1" --jq '.total_count')

# 2. CLAUDE.md adoption (L1+ signal)
CLAUDE_MD=$(gh api "search/code?q=org:$ORG+filename:CLAUDE.md&per_page=1" --jq '.total_count')

# 3. .mcp.json adoption (L2+ signal)
MCP_CONFIGS=$(gh api "search/code?q=org:$ORG+filename:.mcp.json&per_page=1" --jq '.total_count')

# 4. Hooks / quality gates (L3+ signal)
HOOKS=$(gh api "search/code?q=org:$ORG+filename:settings.json+path:.claude&per_page=1" --jq '.total_count')

# 5. Agent definitions (L3+ signal)
AGENTS=$(gh api "search/code?q=org:$ORG+path:.claude/agents&per_page=1" --jq '.total_count')

# 6. Headless CI usage (L4+ signal — agents running unattended)
HEADLESS_CI=$(gh api 'search/code?q=org:'$ORG'+%22claude+-p%22&per_page=1' --jq '.total_count')

# 7. Central skills/dotfiles repo (L3 hard requirement)
CENTRAL_REPO=$(gh api "search/repositories?q=org:$ORG+claude+in:name&per_page=10" --jq '.items[] | .name' | grep -iE "dotfiles|skills|shared|claude-config" | head -1)

# 8. Eval harness (L3 hard requirement) — must use exact path, not substring
EVAL_INFRA=$(gh api "search/code?q=org:$ORG+path:evals+filename:.yaml&per_page=1" --jq '.total_count')
# Also try: filename:eval.config, filename:evalset, path:.evals
```

**Trust the API counts. Distrust substring matches.** "evals" matches `EventRetrievalService` as a substring. Always use `path:` and `filename:` qualifiers, never raw keyword search, for infrastructure signals.

**Cache results.** If the user re-runs within an hour, reuse cached numbers — code search is rate-limited and the org rarely changes that fast.

### Step 1.3: Calibration questions (the unscannable signals)

The scan can't see everything. Three questions surface the Trust Bend:

1. **License vs. adoption gap:**
   "Roughly what % of engineers in this org have weekly-active Claude Code usage? (Not seats provisioned — actually used last week.)"

2. **The Trust Bend test (the most important question):**
   "If the central AI tooling broke at 2am — skills repo, MCP gateway, whatever you have — would anyone get paged? Is there an on-call rotation for AI infrastructure?"

3. **Multi-domain test (L3 vs L4):**
   "Name a customer-facing or revenue-impacting workload that an agent drives end-to-end today, with code merged to production in the last 30 days. Not internal tools — customer-facing."

**Push back on vague answers.** If they say "yes" or "we have governance" — ask for the artifact. Charter doc, on-call rotation link, sample PR. The skill's job is to be the honest mirror most consultants can't be.

---

## Phase 2: Determine the Level

Use this rubric. The org's level is the **highest level where ALL hard requirements are met.** Soft signals (% adoption) shift placement within a level but don't override hard gates.

### Hard requirements per level

| Level | Hard Requirements (ALL must be true) |
|-------|---------------------------------------|
| 0 | Default. No sanctioned tooling, OR sanctioned but <5% weekly-active usage. |
| 1 | Licensed/sanctioned Claude Code with >5% weekly-active. Acceptable-use policy exists. |
| 2 | At least 10% of repos have CLAUDE.md committed. At least one shared artifact (prompt library, internal skills doc) referenced by >1 team. |
| 3 | **Central skills/MCP repo exists** AND **eval harness exists** AND **on-call rotation for AI infra exists** AND ≥30% repo CLAUDE.md adoption. |
| 4 | All of L3, PLUS agent-driven PRs merged to ≥2 customer-facing repos in last 30 days, PLUS skills versioned with deprecation process. |
| 5 | All of L4, PLUS spec-to-ship traceability, PLUS explainability layer for regulated workloads, PLUS humans demonstrably moved up value chain (not just headcount reduction). |

### Soft signals (modulate within level)

| Signal | Range | Maps to |
|--------|-------|---------|
| % repos with CLAUDE.md | 0% / <10% / 10-30% / 30-60% / 60%+ | L0 / L1 / L2 / L3 / L4 |
| % repos with .mcp.json | 0% / <5% / 5-25% / 25-50% / 50%+ | L0 / L1 / L2 / L3 / L4 |
| Headless CI hits | 0 / 1-10 / 10-50 / 50+ | L1-L2 / L2 / L3 / L4 |
| Hook adoption | 0% / scattered / consistent / enforced in CI | L1 / L2 / L3 / L4 |

### Common failure mode: "Yes to all"

When a user self-reports L3 or L4, the scan often shows L2. The diagnostic must surface the gap:

> "You self-report L4. The scan shows: 35% CLAUDE.md adoption (consistent with L2-L3), no central skills repo (fails L3 hard gate), no eval harness (fails L3 hard gate), 17 instances of headless CI (consistent with emerging L3). Calibration question 2 ('on-call rotation?') returned 'no'. **Placement: L2, with credible L3 trajectory in 6-12 months if central infrastructure investment lands.** The gap isn't adoption — it's shared infrastructure."

Be honest. Be specific. Cite the evidence.

### Step 2.1: Present the assessment

```
## Org: [name]
## Level: [N] / 5 — [Level Name]

### Scan evidence:

**Adoption signals (what the org *has*):**
- [X] of [TOTAL] repos with CLAUDE.md ([%])
- [X] of [TOTAL] repos with .mcp.json ([%])
- [X] hook configurations across the org
- [X] headless CI invocations (`claude -p` in workflows)
- [X] agent definitions (`.claude/agents/`)

**Infrastructure signals (what the org *shares*):**
- Central skills repo: [yes/no, with link if yes]
- Eval harness: [yes/no, with sample if yes]
- On-call for AI infra: [yes/no, from calibration]

**Calibration answers:**
- Weekly-active %: [user answer]
- On-call rotation: [user answer]
- Customer-facing agent workload: [user answer]

### Why this is L[N]:

Walk through each level bottom-up, showing what the org has cleared and where it stops. Use the same tone as /level-up — talk to the reader like a colleague, not a grading rubric.

**L0 (Shadow Use): ✓ Past this** — [evidence]
**L1 (Sanctioned Use): ✓ Past this** — [evidence]
**L[X] ([Name]): ✗ Where it stops** — [plain explanation of what's missing and why it matters]

### The short version:
[One paragraph. Honest. Specific. Names the gap, not just the level.]
```

If `--assess` was used, stop here. Otherwise continue to Phase 3.

---

## Phase 3: Your Roadmap

Show ONLY the next level transition. Each transition has 4 workstreams:

1. **Infrastructure** — what shared systems get built
2. **Governance** — policies, approval gates, audit
3. **Enablement** — training, internal docs, prompt libraries
4. **Measurement** — what KPIs prove this level is real

Pick the matching section based on assessed level.

---

### L0 → L1: Get Sanctioned

**What this unlocks:** Engineers stop pasting code into personal ChatGPT. IP stays inside. You can answer "are we using AI?" with a number, not a guess.

**Roadmap:**

1. **Infrastructure: SSO-gated tooling** (1-2 weeks)
   - Procure org-wide Claude Code licenses (or equivalent). SSO integration is non-negotiable — without it you have no audit trail.
   - DLP integration: every prompt and response logged to your existing log pipeline.

2. **Governance: Acceptable-use policy** (1 week)
   - Plain-language policy. What can engineers paste? What's forbidden? What happens to logs?
   - Get sign-off from legal, security, and engineering leadership. Document the sign-off.

3. **Enablement: Onboarding doc** (3 days)
   - One-page "how to start using Claude Code at [Company]." Includes: how to log in, what's allowed, where to ask questions.

4. **Measurement: Baseline adoption** (ongoing)
   - Track: seats provisioned vs. weekly-active engineers. The gap between these two numbers IS your L0/L1 problem.

**Common mistake:** Buying licenses and declaring victory. License procurement is L0.5 at best — until engineers actually use the tool, and security can audit usage, you're not L1.

---

### L1 → L2: Build Shared Infrastructure

**What this unlocks:** Stop reinventing. Engineers across teams share skills, prompt patterns, and review checklists. Productivity gains compound instead of duplicating.

**Roadmap:**

1. **Infrastructure: Central skills/prompts repo** (2-3 weeks)
   - One repo that contains shared CLAUDE.md templates, common skills, MCP configs.
   - Engineers in any repo can `git submodule` or copy from it. Versioned. Reviewed via PR.

2. **Governance: Lightweight committee** (1 week to charter, ongoing)
   - 4-6 people: representatives from platform, security, eng leadership, and senior ICs.
   - Meets monthly. Owns the central repo. Decides what skills get standardised vs. left to teams.

3. **Enablement: Internal AMA + brown bag program** (ongoing)
   - Monthly internal session: someone shows their workflow, others copy what works.
   - Prompt library curated from these sessions, lives in the central repo.

4. **Measurement: Adoption + sentiment dashboard** (1 week setup)
   - Adoption: % repos with CLAUDE.md, % engineers weekly-active, # central skills used.
   - Sentiment: quarterly survey. NPS-style. Track over time.

**Common mistake:** Letting every team build their own thing "to encourage experimentation." That's L1 with extra steps. L2 requires *one* place where shared work lives, even if teams extend it locally.

---

### L2 → L3: Cross the Trust Bend

**This is the hardest transition.** Most enterprises stall here for 6-18 months. It's not a tooling problem — it's a trust problem. Leadership has to decide: are we going to let agents do real work end-to-end, with controls?

**What this unlocks:** Agents merge real PRs to real codebases. Tiger teams demonstrate measurable throughput on bounded domains. You can answer "what's our AI-driven shipping rate?" with a number.

**Roadmap:**

1. **Infrastructure: Eval harness + central MCP gateway** (4-6 weeks)
   - Eval harness: a CI job that runs every skill against a test set of real tickets/PRs. Skills that regress get blocked from merging.
   - Central MCP gateway: one place where MCPs are configured, secrets managed, audit logs collected. Teams pin to the gateway, not to individual MCP configs.

2. **Governance: Tiger team charter + on-call rotation** (2-3 weeks)
   - Charter the first tiger team formally: which domain, which engineers, what success looks like, what's out of scope.
   - On-call rotation for the central skills repo and MCP gateway. **This is the Trust Bend test:** if central AI infra breaks at 2am, someone gets paged. If not, you're not at L3 yet.

3. **Enablement: Agent-driven PR review patterns** (3-4 weeks)
   - How do humans review PRs from agents? Different from human PRs — agents don't get tired, but they hallucinate.
   - Document review checklist. Train reviewers. Track agent PR merge rate vs. revert rate.

4. **Measurement: Bounded autonomy KPIs** (ongoing)
   - Agent PR merge rate (target: rising)
   - Agent PR revert rate (target: <5%)
   - Tiger team throughput vs. baseline (target: 1.5-3x)
   - Eval pass rate (target: >95%, with explicit regression alerts)

**The decisive artifact:** The first agent-authored PR merged to a non-toy codebase, with full audit trail showing eval pass, human reviewer, and audit log entry. Show this to your board. That's L3.

**Common mistake:** Calling it "bounded autonomy" without bounds. If the tiger team can touch any repo, it's not bounded. The bounds (which domain, which repos, which workloads) must be explicit and enforced.

---

### L3 → L4: Govern Autonomy at Scale

**What this unlocks:** Agents work across multiple domains, including customer-facing. Humans review at architecture/security/regulated checkpoints, not every diff. Engineering leverage compounds across the org, not just one tiger team.

**Roadmap:**

1. **Infrastructure: Versioned skills + deprecation process** (4-6 weeks)
   - Every skill in the central repo has a version. Skills that regress are deprecated with a published timeline.
   - Skill registry: searchable, with usage stats, owner, and SLA.

2. **Governance: Checkpoint taxonomy + escalation paths** (3-4 weeks)
   - Define which changes require human review and at what stage: architecture (per-design-doc), security (per-PR for security-sensitive paths), regulated (per-change-control).
   - Escalation paths: when an agent hits ambiguity, who does it ask? Document the routing.

3. **Enablement: Domain-by-domain rollout playbook** (ongoing)
   - Each new domain follows the same playbook: charter, eval harness, on-call, KPIs, rollback plan.
   - Repeatable. Owned by the platform team, executed by domain teams.

4. **Measurement: Multi-domain throughput + safety KPIs** (ongoing)
   - Domains where agents drive end-to-end: target growth quarter over quarter.
   - Safety: agent-caused incidents, MTTR, audit log completeness.

**Common mistake:** Trying to govern autonomy with the same review density as L2. If humans review every diff, you don't have governed autonomy — you have manual review with extra latency.

---

### L4 → L5: Industrialise

**This is rare.** Most regulated enterprises will not need L5 in 2026. If your governance team isn't already debating "what does explainability look like for AI-driven changes?" you're not within striking distance.

**Roadmap (compressed — at L4 you have the platform team to figure out details):**

1. **Infrastructure: Spec-to-ship traceability** — every shipped change traces back to a spec, with full agent decision log.
2. **Governance: Explainability layer for regulated workloads** — human-readable rationale for every regulated change, audited by compliance.
3. **Enablement: Engineers move up the value chain** — measured: more time on architecture, product, customer interface. Less on individual diffs.
4. **Measurement: System-level metrics** — not "lines of code per agent" but "feature throughput," "incident rate," "developer satisfaction."

**The L5 test:** Can you point to three roles in the org that *grew in scope* (not headcount alone) because of agent autonomy? If the only story is reduction, you're not at L5 — you're at L4 with cost optimisation.

---

## Phase 4: Generate Dashboard

After Phases 1-3, ALWAYS generate an HTML dashboard and open it in the browser. Same visual language as `/level-up`, adapted for L0-L5.

### Placeholder tokens

- `{{LEVEL_NUMBER}}` — assessed level (0-5)
- `{{LEVEL_NAME}}` — level name
- `{{ORG_NAME}}` — GitHub org scanned
- `{{SUMMARY_TEXT}}` — the "short version" paragraph
- `{{EVIDENCE_CARDS}}` — HTML for each scan signal (see card format)
- `{{NEXT_LEVEL_NUMBER}}` — current + 1
- `{{NEXT_LEVEL_NAME}}` — name of next level
- `{{GAP_EXPLANATION}}` — plain English explanation of what's missing
- `{{ROADMAP_STEPS}}` — HTML for each of the 4 workstreams
- `{{PROGRESS_DOTS}}` — 6 dots (0-5)
- `{{LEVELS_TABLE_ROWS}}` — 6 rows for the reference table

### Card format

For each scan signal, generate a card. Show actual numbers from the scan.

```html
<div class="cap-card">
  <div class="cap-icon">✓</div>
  <div class="cap-title">CLAUDE.MD ADOPTION</div>
  <div class="cap-detail">34 of 96 repos (35%)<br>Consistent with L2-L3 threshold</div>
</div>
```

For gaps blocking the next level:

```html
<div class="cap-card missing">
  <div class="cap-icon">✗</div>
  <div class="cap-title">CENTRAL SKILLS REPO</div>
  <div class="cap-detail">No org-level skills/dotfiles repo found<br>Required to clear L2→L3</div>
</div>
```

### Roadmap step format (4 workstreams)

```html
<div class="step">
  <div class="step-num">1</div>
  <div class="step-body">
    <div class="step-title">Infrastructure: Eval harness + central MCP gateway</div>
    <div class="step-desc">[Description from roadmap section]</div>
    <div class="step-time">~4-6 weeks</div>
  </div>
</div>
```

### Progress dots (6 levels)

```html
<div class="dot done"><span>0</span></div>
<div class="dot done"><span>1</span></div>
<div class="dot current"><span>2</span></div>
<div class="dot"><span>3</span></div>
<div class="dot"><span>4</span></div>
<div class="dot"><span>5</span></div>
```

### HTML template

```html
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>{{ORG_NAME}} | Level {{LEVEL_NUMBER}} | Enterprise Claude Code Maturity</title>
<style>
  * { margin: 0; padding: 0; box-sizing: border-box; }

  body {
    background: #0a0a0a;
    color: #fff;
    font-family: Consolas, 'Courier New', monospace;
    padding: 0;
    min-height: 100vh;
  }

  .container { max-width: 960px; margin: 0 auto; padding: 48px 40px 64px; }

  .top-bar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 56px; }
  .top-bar h1 { font-size: 22px; font-weight: 700; letter-spacing: 4px; text-transform: uppercase; color: #fff; }
  .top-bar h1 .cc { color: #d4845a; }
  .top-bar .brand { font-size: 12px; color: #555; letter-spacing: 1px; }

  .hero { display: flex; gap: 48px; align-items: flex-start; margin-bottom: 48px; }
  .level-display { flex-shrink: 0; text-align: center; min-width: 200px; }
  .level-number { font-size: 140px; font-weight: 400; color: #f59e0b; line-height: 1; margin-bottom: 8px; }
  .level-label { font-size: 14px; letter-spacing: 3px; text-transform: uppercase; color: #fff; margin-bottom: 4px; font-weight: 700; }
  .level-name { font-size: 20px; color: #f59e0b; letter-spacing: 1px; font-weight: 700; }
  .org-name { font-size: 14px; color: #999; letter-spacing: 2px; text-transform: uppercase; margin-top: 8px; }

  .summary-box { flex: 1; border: 1px solid #222; padding: 24px; color: #ccc; font-size: 14px; line-height: 1.7; }

  .progress { display: flex; justify-content: center; gap: 4px; margin-bottom: 32px; padding: 16px 0; border-top: 1px solid #1a1a1a; border-bottom: 1px solid #1a1a1a; }
  .dot { width: 110px; text-align: center; padding: 10px 0; font-size: 12px; color: #333; position: relative; }
  .dot::before { content: ''; display: block; width: 10px; height: 10px; border: 1px solid #333; margin: 0 auto 6px; }
  .dot.done::before { background: #4ade80; border-color: #4ade80; }
  .dot.done { color: #4ade80; }
  .dot.current::before { background: #f59e0b; border-color: #f59e0b; width: 14px; height: 14px; }
  .dot.current { color: #f59e0b; font-weight: 700; }

  .section-label { font-size: 20px; letter-spacing: 4px; text-transform: uppercase; color: #fff; margin-bottom: 20px; padding-bottom: 10px; border-bottom: 1px solid #333; font-weight: 700; }

  .capabilities { margin-bottom: 40px; }
  .cap-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(220px, 1fr)); gap: 8px; }
  .cap-card { border: 1px solid #222; padding: 10px 12px; background: #111; transition: all 0.25s ease; }
  .cap-card:hover { padding: 18px 16px; border-color: #444; background: #1a1a1a; box-shadow: 0 8px 24px rgba(0,0,0,0.6); }
  .cap-card.missing { border-color: #1a1a1a; background: transparent; opacity: 0.5; }
  .cap-icon { font-size: 14px; margin-bottom: 4px; color: #4ade80; display: inline-block; margin-right: 6px; }
  .cap-card.missing .cap-icon { color: #555; }
  .cap-title { font-size: 12px; letter-spacing: 2px; text-transform: uppercase; color: #fff; margin-bottom: 4px; font-weight: 700; display: inline; }
  .cap-card.missing .cap-title { color: #555; }
  .cap-detail { font-size: 11px; color: #999; line-height: 1.4; margin-top: 4px; }

  .next-level { margin-bottom: 56px; }
  .next-header { font-size: 22px; color: #fff; margin-bottom: 12px; font-weight: 700; }
  .next-header span { color: #f59e0b; }
  .gap-text { color: #bbb; font-size: 14px; line-height: 1.6; margin-bottom: 24px; max-width: 720px; }

  .steps { display: flex; flex-direction: column; gap: 16px; }
  .step { display: flex; gap: 20px; border: 1px solid #222; padding: 24px; background: #111; }
  .step-num { font-size: 28px; color: #f59e0b; flex-shrink: 0; width: 36px; font-weight: 700; }
  .step-body { flex: 1; }
  .step-title { font-size: 16px; color: #fff; margin-bottom: 10px; font-weight: 700; }
  .step-desc { font-size: 14px; color: #bbb; line-height: 1.7; margin-bottom: 10px; }
  .step-time { font-size: 12px; color: #666; letter-spacing: 1px; text-transform: uppercase; }

  .reference { margin-bottom: 48px; }
  .ref-table { width: 100%; border-collapse: collapse; }
  .ref-table th { text-align: left; color: #555; font-size: 11px; font-weight: 400; text-transform: uppercase; letter-spacing: 1px; padding: 10px 16px; border-bottom: 1px solid #222; }
  .ref-table td { padding: 10px 16px; border-bottom: 1px solid #111; font-size: 13px; }
  .lvl-num { color: #555; width: 40px; }
  .lvl-name { color: #ccc; width: 220px; }
  .lvl-desc { color: #666; }
  .ref-table .current-row td { color: #f59e0b; }
  .ref-table .current-row .lvl-num { color: #f59e0b; }
  .ref-table .current-row .lvl-name { color: #f59e0b; }
  .ref-table .done-row td { color: #4ade80; opacity: 0.5; }

  .footer { text-align: center; padding-top: 32px; border-top: 1px solid #1a1a1a; color: #333; font-size: 12px; letter-spacing: 1px; }
</style>
</head>
<body>
<div class="container">

  <div class="top-bar">
    <h1>Enterprise Maturity / <span class="cc">Claude Code</span></h1>
    <div class="brand">/enterprise-level-up</div>
  </div>

  <div class="hero">
    <div class="level-display">
      <div class="level-label">Org Level</div>
      <div class="level-number">{{LEVEL_NUMBER}}</div>
      <div class="level-name">{{LEVEL_NAME}}</div>
      <div class="org-name">{{ORG_NAME}}</div>
    </div>
    <div class="summary-box">{{SUMMARY_TEXT}}</div>
  </div>

  <div class="progress">{{PROGRESS_DOTS}}</div>

  <div class="capabilities">
    <div class="section-label">Scan Evidence</div>
    <div class="cap-grid">{{EVIDENCE_CARDS}}</div>
  </div>

  <div class="next-level">
    <div class="section-label">Next Level Roadmap</div>
    <div class="next-header">L<span>{{NEXT_LEVEL_NUMBER}}</span>: {{NEXT_LEVEL_NAME}}</div>
    <div class="gap-text">{{GAP_EXPLANATION}}</div>
    <div class="steps">{{ROADMAP_STEPS}}</div>
  </div>

  <div class="reference">
    <div class="section-label">All 6 Levels</div>
    <table class="ref-table">
      <thead><tr><th>Level</th><th>Name</th><th>What It Means</th></tr></thead>
      <tbody>{{LEVELS_TABLE_ROWS}}</tbody>
    </table>
  </div>

  <div class="footer">
    Run /enterprise-level-up again next quarter to track progress.
  </div>

</div>
</body>
</html>
```

### After writing the HTML

1. Write to `~/Desktop/enterprise-level-up-{{ORG_NAME}}.html`
2. Open with `open` (macOS) / `xdg-open` (Linux) / `start` (Windows)
3. Tell the user the dashboard is open

---

## Phase 5: Build It Now (optional)

Ask: "Want me to draft the first artifact for your roadmap?"

If yes, generate the appropriate first-step artifact:

- **L0 → L1:** Acceptable-use policy template + SSO config checklist
- **L1 → L2:** Central skills repo scaffold (README, folder structure, CONTRIBUTING.md, charter for governance committee)
- **L2 → L3:** Tiger team charter template + eval harness starter (CI workflow YAML + sample evals)
- **L3 → L4:** Multi-domain rollout playbook + checkpoint taxonomy doc
- **L4 → L5:** Industrialisation reference architecture + explainability layer spec

These are starting points, not finished artifacts. Make them specific to the org based on what the scan found.

---

## Notes for Future Versions

- **GitHub-only for v1.** GitLab/Bitbucket scanning would mirror the same logic via their APIs but isn't implemented.
- **No artifact upload mode yet.** If a consultant needs to assess an org they can't scan, they'd have to feed evidence manually. Future v2 could accept a folder of artifacts (PDFs, screenshots, sample CI configs).
- **Calibration is alive.** As more orgs are scanned, the thresholds (e.g. 30% CLAUDE.md = L3 floor) should be tuned. Treat the rubric as a starting point, not gospel.
- **The Trust Bend (L2→L3) is the most-detailed transition for a reason.** Most enterprises stall here. If you're refining this skill, that's the section that compounds the most value.

---

**Version:** 1.0.0
**Built on top of `/level-up` (the GenAI Circle individual mastery framework).**
