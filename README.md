# ShapeShip for OhMyOpenCode

> **A Shape Up methodology harness for [OhMyOpenAgent](https://github.com/ohmyopencode)** — using OMO as the runtime and Shape Up as the process, with tool-backed state persistence and 3-stream QA.

## Architecture

```
┌─────────────────────────────────────┐
│  OMO (runtime)                      │
│  - Sisyphus/Atlas orchestration      │
│  - Boulder state management          │
│  - Category routing (explore/oracle/ │
│    deep/visual-engineering)          │
│  - Session continuity                │
│  - 5-agent review-work              │
│  - Momus plan rejection              │
├─────────────────────────────────────┤
│  ShapeShip skills (methodology)      │
│  - shape-up                         │
│  - work-orchestration                │
│  - qa-orchestration (+ 3 streams)   │
│  - qa-criteria                       │
│  - retro-orchestration               │
│  - session-protocols                 │
│  - frontend-design                  │
├─────────────────────────────────────┤
│  4 commands in opencode.json         │
│  - /shape → shape-up skill           │
│  - /work  → work-orchestration       │
│  - /qa    → qa-orchestration         │
│  - /retro → retro-orchestration      │
├─────────────────────────────────────┤
│  State tools plugin                  │
│  - update_hill (hill chart tracking) │
│  - checkpoint (audit trail)          │
│  - verify_scope (run ./verify.sh)    │
│  - compaction hook (state recovery)  │
├─────────────────────────────────────┤
│  Project files                       │
│  - AGENTS.md (context injection)     │
│  - product.md (vision)               │
│  - architecture.md (decisions)       │
│  - brand.md (design system)          │
│  - verify.sh (deterministic checks)  │
│  - cycles/ (shape up artifacts)      │
└─────────────────────────────────────┘
```

## Quick Start

### 1. Install OMO

```bash
cd your-project
opencode plugin oh-my-openagent
```

### 2. Apply the harness

```bash
cd your-project
/path/to/shapeship-omo/scripts/install.sh .
```

### 3. Build the state tools plugin

```bash
cd .opencode/plugin
npm install
npm run build
```

### 4. Configure your project

Edit these template files with your project details:

- `AGENTS.md` — Stack, NFRs, constraints, git protocol, model routing
- `product.md` — Vision and users
- `architecture.md` — Tech stack and principles
- `verify.sh` — Add your project's verification steps

### 5. Start your first cycle

```bash
./scripts/init-cycle.sh cycle-1
```

### 6. Shape

```
/shape --new-project    # New product: vision → MVP → pitch
/shape --brand          # Design system only
/shape                  # Next feature pitch
```

## Commands

### `/shape` — Shape a Pitch

Three modes:
- `--new-project`: Product Vision → MVP Identification → First Pitch (creates `product.md`, triggers `--brand`)
- `--brand`: Design system creation only (creates `brand.md`)
- _(no flag)_: Standard next-feature pitch

Creates:
- `cycles/[current]/pitch.md`
- `cycles/[current]/scopes/[scope-id].json` (one per scope)
- `cycles/[current]/design/[scope-id]/breadboard.html`

Includes adversarial Checkpoint 2.5 (simplicity, integration, scope honesty, future-PM, architecture stress tests).

### `/work` — Build a Shaped Scope

Three routes:
- **Full Pipeline**: Explore → CP1 → Plan → CP2 → Oracle Review → CP3 → Implement → Verify → CP4
- **Lightweight** (bug): Fix directly → test → verify.sh → PR
- **Spike**: Investigate only (Hephaestus timebox) → validation proof

Agent routing:
| ShapeShip Role | OMO Category | Used For |
|----------------|-------------|----------|
| Researcher | `explore` | Read-only codebase exploration |
| Reviewer/Oracle | `oracle` | Architecture review, GO/NO-GO |
| Implementer | `deep` / `visual-engineering` | Plan + build |
| Verifier | `deep` + verify_scope | Post-code verification |

### `/qa` — Independent Quality Review

**Must run in a fresh session.** Three review streams:

| Stream | What | OMO Route | Checks |
|--------|------|-----------|--------|
| 1. Requirements & Edge Cases | Pitch scenario coverage, no-go compliance, edge case hunting | `deep` + `explore` | Every test_scenario tested, no-gos honoured, edge cases explored |
| 2. Security | OWASP Top 10, input validation, auth, data exposure | `oracle` | A01–A07, dependency audit, injection, auth bypass |
| 3. Architecture & Clean Code | Plan vs. implementation match, module boundaries, code quality | `oracle` | Deviations from plan, layer violations, type safety, dead code, pattern consistency |

Severity triage: 🔴 BLOCKING (ship blocker) / 🟡 SHOULD FIX / 🟢 MINOR
Any 🔴 = overall verdict is BLOCK.

Output: `cycles/[current]/scopes/qa-[scope-id].md`

### `/retro` — Cycle Retrospective & Graduation

7-step process:
1. Gather all cycle artifacts
2. Summarise cycle
3. Propose graduations (evidence-based, one per item)
4. 🛑 STOP — human approves/rejects each
5. Apply approved changes (one commit per file)
6. Write `cycles/_seeds.md` for next cycle
7. Write `cycles/[current]/retro.md`

Graduations go to: AGENTS.md, skill files, verify.sh, architecture.md, brand.md, cycles/_seeds.md

## Files

```
.opencode/
  opencode.json              # Commands + OMO plugin config
  command/
    shape.md                 # /shape command template
    work.md                  # /work command template
    qa.md                    # /qa command template
    retro.md                 # /retro command template
  skills/
    shape-up/SKILL.md        # Shape Up methodology
    work-orchestration/SKILL.md  # Build pipeline
    qa-orchestration/SKILL.md    # 3-stream QA review
    qa-criteria/SKILL.md         # QA severity & coverage criteria
    retro-orchestration/SKILL.md  # Retrospective & graduation
    session-protocols/SKILL.md   # Progress notes & compaction
    frontend-design/SKILL.md     # Brand-compliant UI
  plugin/
    src/index.ts             # State tools (update_hill, checkpoint, verify_scope)
    package.json
    tsconfig.json

AGENTS.md                    # Context injection (replace with your project details)
product.md                   # Product vision (template)
architecture.md              # Tech stack & principles (template)
verify.sh                    # Deterministic verification (template)
scripts/
  install.sh                 # Apply harness to any project
  init-cycle.sh              # Create a new cycle from template
  create-progress-note.sh    # Create progress notes
  update-scope.sh            # Update scope JSON fields
  mirror-learnings.sh        # Mirror OMO notepads to cycle learnings
cycles/
  _template/                 # Cycle template
  _seeds.md                  # Seeds from previous retro
  [current]/
    cycle.json
    pitch.md
    learnings/
    design/
    progress/
    scopes/
```

## What This Harness Does That OMO Doesn't

| Feature | OMO Alone | With ShapeShip Harness |
|---------|-----------|----------------------|
| Methodology | General-purpose planning | Shape Up (appetites, struggling moments, pitches, scopes) |
| Adversarial challenge | Momus review (plan quality) | + CP2.5 design stress tests (simplicity, scope honesty, future-PM) |
| QA | 5-agent review-work (generic criteria) | + 3-stream QA (requirements/edge cases, security, architecture/clean code) |
| State persistence | boulder.json (task tracking) | + .shapeship/state.json (hill charts, checkpoints, verify results) |
| Context recovery | Auto-compaction | + State re-injection on compaction (hill position, last checkpoint) |
| Cycle management | None | cycles/ directory, scope JSONs, progress notes, retros, learnings |
| Retro graduation | None | Evidence-based proposals, human-gated, one commit per file |
| New project shaping | Prometheus interview | + Phase 0 (vision), Phase 1 (MVP), Phase 2 (first pitch with appetite) |

## What OMO Provides That We Use Directly

- **Agent routing** — Sisyphus, Atlas, Hephaestus, Oracle, Momus, explore
- **Boulder state** — Task tracking, session continuity, session resume
- **review-work** — 5-agent parallel review (used for Stream 2 and 3)
- **Session management** — Auto-compaction, progress tracking
- **git-master** — Commit conventions, PR workflow
- **Category routing** — `explore`, `oracle`, `deep`, `visual-engineering`

## State Tools Plugin

The thin plugin at `.opencode/plugin/` provides three tools and one hook:

- **`update_hill`** — Move hill position for a scope (0.0 → 1.0). Persists to `.shapeship/state.json`.
- **`checkpoint`** — Mark a human-gated decision with approved/changes_requested/blocked. Creates an audit trail.
- **`verify_scope`** — Run `./verify.sh` and capture pass/fail result into state.
- **`experimental.session.compacting`** — Re-injects state (hill positions, checkpoints) after context compaction so the LLM doesn't lose track.

Build it:
```bash
cd .opencode/plugin
npm install
npm run build
```

## Comparison with Shape Ship v5 (Claude Code)

| Aspect | SS v5 (Claude Code) | This Harness (OMO) |
|--------|---------------------|---------------------|
| Agent isolation | Hard tool restrictions per agent | Prompt-guided categories (OMO routes) |
| State | Session-only, no persistence | `.shapeship/state.json` persists across sessions |
| Compaction | Manual `/compact` | Auto + state re-injection |
| QA streams | 5 qualitative checks, sequential | 3 explicit streams (requirements, security, architecture) |
| Architecture review | Pre-code only (in /work) | Pre-code + post-code (in /qa Stream 3) |
| New project shaping | Not supported | Phase 0 (vision) + Phase 1 (MVP) + Phase 2 (pitch) |
| Parallel review | Sequential only | OMO's 5-agent review-work available |
| Git worktrees | Claude Code built-in | Not yet (future: boulder.json worktree tracking) |

## License

MIT