# Shape Ship for OhMyOpenCode

> **A Shape Up methodology harness for [OhMyOpenCode](https://github.com/ohmyopencode)** — porting the battle-tested Shape Ship v5 from Claude Code to OhMyOpenCode's agent architecture.

[![Tests](https://img.shields.io/badge/tests-48%2F48%20passing-brightgreen)](./tests/test-workflow.sh)
[![Shape Up](https://img.shields.io/badge/methodology-Shape%20Up-blue)](https://basecamp.com/shapeup)

## What This Is

Shape Ship is a **development harness** — not a framework, not a boilerplate. It's a set of conventions, skills, and scripts that turn OhMyOpenCode into a disciplined Shape Up machine.

### Key Features

- **Three-mode shaping** — `/shape --new-project` for new products, `/shape --brand` for design systems, `/shape` for next features
- **Four-agent pipeline** — Explore → Oracle → Implement → Verify with human checkpoints
- **Deterministic verification** — `verify.sh` runs after every implementation
- **Knowledge compounding** — Cycle learnings graduate into config via `/retro`
- **Privacy-first** — No message content storage, team-level aggregation only

## Quick Start

### 1. Install

```bash
# Clone into your project
cd your-project
git clone https://github.com/secondstackdev/shapeship-omo.git .

# Or copy files manually
cp -r shapeship-omo/* .
```

### 2. Configure

Edit these files with your project details:

```bash
# Project context
vim AGENTS.md          # Stack, NFRs, constraints, git protocol
vim product.md          # Vision and users
vim architecture.md     # Tech stack and principles
vim verify.sh           # Add your project's verification steps
```

### 3. Shape

```bash
# New product: Phase 0 (vision) → Phase 1 (MVP) → Phase 2 (first pitch)
# Sisyphus loads shape-up skill, interviews you, produces pitch.md + scope JSONs
/shape --new-project

# Existing product: next feature pitch
/shape

# Design system
/shape --brand
```

### 4. Build

```bash
# Sisyphus orchestrates: explore → checkpoint → oracle → checkpoint → implement → verify
/work pulse-auth
```

### 5. QA

```bash
# Independent review in fresh session
# Loads qa-criteria skill, checks scenarios, no-gos, design compliance
/qa pulse-auth
```

### 6. Retro

```bash
# Cycle retrospective: gather → propose → checkpoint → apply → seeds
/retro
```

## File Structure

```
.
├── AGENTS.md                           # Project context (replaces CLAUDE.md)
├── product.md                          # Vision (enriched by --new-project)
├── architecture.md                     # Cross-cycle principles
├── verify.sh                           # Deterministic verification script
├── README.md                           # This file
│
├── .opencode/
│   └── skills/
│       ├── shape-up/SKILL.md           # Shaping methodology (3 modes)
│       ├── qa-criteria/SKILL.md        # QA heuristics (severity triage)
│       ├── session-protocols/SKILL.md  # Progress tracking
│       ├── frontend-design/SKILL.md    # Design system compliance
│       ├── work-orchestration/SKILL.md # /work pipeline (explore→oracle→implement)
│       ├── qa-orchestration/SKILL.md   # /qa workflow (independent review)
│       └── retro-orchestration/SKILL.md # /retro workflow (knowledge graduation)
│
├── scripts/
│   ├── update-scope.sh                 # Update scope JSON fields
│   ├── create-progress-note.sh         # Generate progress note
│   ├── init-cycle.sh                   # Initialize new cycle from template
│   └── mirror-learnings.sh            # Mirror .sisyphus notepads to cycles
│
├── tests/
│   └── test-workflow.sh               # End-to-end test (48 assertions)
│
└── cycles/
    ├── _template/                      # Templates for new cycles
    │   ├── cycle.json
    │   ├── pitch.md
    │   ├── retro.md
    │   ├── scope.json
    │   └── learnings/
    │       ├── conventions.md
    │       ├── gotchas.md
    │       └── decisions.md
    │
    └── [cycle-name]/                   # Created by init-cycle.sh or /shape
        ├── cycle.json
        ├── pitch.md
        ├── retro.md
        ├── mvp-brief.md               # (new-project mode only)
        ├── learnings/
        │   ├── conventions.md
        │   ├── gotchas.md
        │   └── decisions.md
        ├── scopes/
        │   ├── [scope-id].json
        │   └── qa-[scope-id].md
        ├── design/
        │   └── [scope-id]/
        │       ├── breadboard.html
        │       └── mockup-approved.html
        └── progress/
            └── [YYYY-MM-DD]-[scope-id]-[brief].md
```

## How It Works

### The `/work` Pipeline

```
Explore (category=explore)
  ↓
🛑 CHECKPOINT 1 — Human reviews research findings
  ↓
Oracle (subagent_type=oracle)
  ↓
🛑 CHECKPOINT 2 — Human reviews GO/NO-GO
  ↓
Mockup (if has_hero_screens, load frontend-design skill)
  ↓
🛑 CHECKPOINT 2.5 — Human selects mockup variant
  ↓
Implement (category=deep or visual-engineering)
  ↓
Verify (./verify.sh + lsp_diagnostics + tests)
  ↓
🛑 CHECKPOINT 3 — Human confirms ready for QA
```

### Scope JSON

Every scope is a JSON file with structured fields:

```json
{
  "id": "pulse-auth",
  "title": "OAuth Integrations + Team Setup",
  "scope_type": "full-stack",
  "status": "shaped",
  "hill_position": 0.0,
  "appetite_weeks": 1.5,
  "project_context": {
    "is_new_project": true,
    "is_mvp_scope": true,
    "cycle_number": 1,
    "mvp_rationale": "Without OAuth, no data flows...",
    "cycle_2_seeds": []
  },
  "tasks": [...],
  "unknowns": [...],
  "test_scenarios": [...],
  "architecture_decisions": [...],
  "no_gos": ["Store message content", "Request write permissions"],
  "rabbit_holes": ["Slack bot vs workspace token"],
  "open_questions": ["Should we support reconnecting?"]
}
```

### Test Scenarios

The QA process verifies each test scenario:

| Scenario ID | Description | Result |
|---|---|---|
| ts1-auth | Manager clicks 'Connect Slack', grants permissions | PASS |
| ts2-auth | Manager adds 3 team members, saves successfully | PASS |
| ts3-auth | OAuth token encrypted, never exposed in frontend | PASS |

### Severity Triage

| Emoji | Severity | Examples |
|-------|----------|----------|
| 🔴 | BLOCKING | Pitch scenario fails, security vuln, verify.sh fails |
| 🟡 | SHOULD FIX | Edge case, accessibility, missing test, perf regression |
| 🟢 | MINOR | Layout nit, copy inconsistency |

## Differences from Claude Code Shape Ship

| Feature | Claude Code | OhMyOpenCode |
|---------|-------------|--------------|
| **Orchestrator** | Claude (self-orchestrated) | Sisyphus (dedicated) |
| **Agents** | Persistent with memory | Ephemeral, context-passed |
| **Hooks** | `PostToolUse`, `Stop` | Built into verification loop |
| **QA** | Verifier agent | `review-work` skill (5 parallel) |
| **Context file** | `CLAUDE.md` | `AGENTS.md` |
| **Compaction** | Manual `/compact` | Automatic |
| **Token routing** | Explicit Haiku delegation | Category-based automatic |

## Example: Pulse (Team Health Dashboard)

The `cycles/cycle-1/` directory contains a complete worked example:

- **product.md** — Full vision with 3 user types and 5 riskiest assumptions
- **mvp-brief.md** — Explicit exclusions (10 things NOT in v1)
- **pitch.md** — 6-week pitch with rabbit holes, no-gos, test scenarios
- **4 scopes** — `pulse-auth`, `pulse-signals`, `pulse-dashboard`, `pulse-alerts`

Run the test suite to validate:

```bash
./tests/test-workflow.sh
# 48/48 tests passing
```

## Testing

```bash
# Run full test suite
./tests/test-workflow.sh

# Test a specific scope
./scripts/update-scope.sh pulse-auth hill_position 0.5
./scripts/create-progress-note.sh pulse-auth "oauth-complete"
```

## Contributing

1. Shape a feature using `/shape`
2. Build it using `/work`
3. QA it using `/qa`
4. Graduate learnings using `/retro`

The harness improves itself through retrospectives. Every cycle makes the next one better.

## Credits

- **Shape Up** by [Basecamp](https://basecamp.com/shapeup) — the methodology
- **Shape Ship v5** by [secondstackdev](https://github.com/secondstackdev/shapeship) — the original Claude Code harness
- **OhMyOpenCode** — the execution substrate

## License

MIT
