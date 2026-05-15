# Oh My Agent × Shape Up — Harness Requirements

> **What this document is:** A requirements artifact for configuring Oh My OpenAgent (OmO) to run Shape Up processes. Written so OmO's Prometheus agent can read it as requirements and produce the skills, commands, config, and data structures needed. Each section includes the ideation behind the decision — not just what to build, but why.

---

## 1. Platform Context

Shape Ship v5 runs on **Claude Code** (Anthropic's CLI). This harness moves to **OpenCode + Oh My OpenAgent (OmO)** — a different execution substrate with different tool APIs, hook systems, and agent primitives.

### What changes at the platform level

| Shape Ship (Claude Code) | OmO (OpenCode) | Notes |
|---|---|---|
| `.claude/commands/*.md` | `.opencode/command/*.md` | Different invocation format |
| `.claude/skills/*/SKILL.md` | `.opencode/skills/*/SKILL.md` | Same concept, different loader |
| `CLAUDE.md` (auto-injected) | `AGENTS.md` (OmO transform hook injects) | Rename + reformat |
| `Agent(subagent_type="researcher")` | `task(subagent_type="librarian")` | Named OmO agents |
| `Agent(subagent_type="reviewer")` | Momus agent | Critical review agent |
| `Agent(subagent_type="implementer")` | Atlas → Sisyphus-Junior | Orchestrated via Atlas |
| `Agent(subagent_type="verifier")` | `review-work` skill (5 parallel) | Stronger, in-session |
| `TodoWrite` tool | Atlas built-in todo management | Automatic, not explicit |
| `AskUserQuestion` tool | Prometheus interview flow | Plain text Q&A |
| Stop hook → `verify.sh` | `tool.execute.after` hook | Different config format |
| `/compact` (manual) | `experimental.session.compacting` | Automatic via hook |
| Haiku delegation (explicit) | Category-based model routing | Automatic by task type |

### What we keep identically

- `cycles/` directory structure (all files, naming, schema)
- Scope JSON schema (all fields — adds two new fields, see §5)
- `verify.sh` (wired into OmO's stop hook instead of Claude Code's)
- `brand.md` and `product.md` (referenced by skills and commands)
- `architecture.md` (referenced during shaping)

---

## 2. The New Project Shaping Gap

### Problem

Shape Ship's `/shape` command assumes you already have a product and are pitching the next feature. It jumps straight into appetite → struggling moment → pitch. For a **new product**, this is wrong — there is no existing product context, no `product.md`, no established user types. Forcing a 6-week pitch before understanding the full product vision leads to MVPs that don't prove core value and pitches that optimise for the wrong thing.

### The fix: three `/shape` modes

```
/shape --new-project   →  Product Vision → MVP Identification → First Pitch
/shape                 →  Standard next-feature pitch (product.md must exist)
/shape --brand         →  Design system creation only (unchanged)
```

### New Project Flow (Phase 0 → Phase 1 → Phase 2)

**Phase 0 — Product Vision** (no appetite constraint, no scope yet)

The goal is to understand the full potential of the product before deciding what to build first. This produces a rich `product.md` and seeds the first `brand.md` creation.

Interview questions:
1. What is this product in one sentence? Who is it fundamentally for?
2. What is the full potential? What does wild success look like in 3-5 years?
3. Walk me through every type of person who might use this. For each: what are they trying to accomplish? What frustrates them today? What do they resort to?
4. What's the one thing this product does better than anything that exists today?
5. If you could only build three things, what would they be and why?
6. What does the competitive landscape look like? Who's tried this and what happened to them?
7. What are the riskiest assumptions — the things that, if wrong, mean the whole product fails?

Output: Updated `product.md` with full vision, user types, success outcomes, strategic context, and riskiest assumptions. Prompt to run `/shape --brand` before proceeding to Phase 1.

**Phase 1 — MVP Identification**

Compress the full vision into its minimum viable expression.

Interview questions:
1. From everything in the vision, what is the thinnest slice that still proves the core value?
2. The test: would this alone make someone switch from their current workaround?
3. What are we explicitly NOT building in v1? (This is as important as what we are building.)
4. Which riskiest assumption does the MVP need to validate?
5. What does "done" look like for MVP? How will we know it worked?

Output: MVP brief — a one-paragraph description of the MVP, a list of what's explicitly excluded, and the single assumption being validated. Not yet time-bounded.

**Phase 2 — First Pitch** (applies 6-week constraint to MVP brief)

Now run the standard Shape Up pitch process (Phases B and C from the existing `/shape` command), but:
- The struggling moment is drawn from the MVP brief, not invented fresh
- The appetite is applied to the MVP brief: what fits in 6 weeks? What gets pushed to cycle 2?
- The pitch.md gets an additional section: **MVP Rationale** (why this is the right first slice) and **Cycle 2 Seeds** (what deliberately comes next)
- `product.md` is NOT updated during this phase — it was set in Phase 0

**Subsequent features** (standard `/shape` with no flag):
- Reads existing `product.md` for context
- Skips Phases 0 and 1 entirely
- Begins at Phase A (struggling moment + appetite) as today

### Why this matters for OmO specifically

Prometheus's interview-first style is well-suited to Phase 0. The product vision conversation is exactly the kind of open-ended exploration Prometheus is designed for. The key addition is **structure** — without explicit phases, Prometheus will collapse vision work into a single pitch, producing an under-baked MVP that doesn't serve the user's actual intent.

---

## 3. Process Inventory

### OmO handles natively — do not retool

| Process | OmO mechanism | Action |
|---|---|---|
| Planning interview | Prometheus + Metis (gap analysis) | Use with shape-up skill loaded |
| Implementation orchestration | Atlas → Sisyphus-Junior pipeline | Use as-is |
| Spike investigations | Hephaestus + background agents | Map `needs_spike: true` to Hephaestus |
| Session learnings | `.sisyphus/notepads/{plan}/learnings.md` | Keep + mirror to `cycles/[current]/learnings/` at retro |
| Atomic commits | git-master skill (3+ files → 2+ commits) | Use as-is |
| PR verification gates | CI → review-work → Cubic | Use as-is |
| Hash-anchored edits | Hashline (content hash per line) | Use as-is — no Shape Ship equivalent |
| Multi-model routing | Category system | Replaces explicit Haiku delegation |
| Background agents | `run_in_background: true` | Use for parallel spike investigations |
| Context injection | AGENTS.md transform hook | Replaces CLAUDE.md auto-injection |

### Shape Ship processes to port as OmO skills/commands

| Process | Mechanism | Port as |
|---|---|---|
| Shape Up methodology | `/shape` command discipline | `.opencode/skills/shape-up/SKILL.md` |
| QA criteria (severity, coverage) | Verifier agent + qa-criteria skill | `.opencode/skills/qa-criteria/SKILL.md` |
| Session protocols | Progress notes, compaction guidance | `.opencode/skills/session-protocols/SKILL.md` |
| Frontend design system | brand.md + frontend-design skill | `.opencode/skills/frontend-design/SKILL.md` |
| `/shape` command | Full pitch flow incl. new-project mode | `.opencode/command/shape.md` |
| `/work` command | Scope-driven pipeline | `.opencode/command/work.md` |
| `/qa` command | Independent QA session | `.opencode/command/qa.md` |
| `/retro` command | Cycle retro + graduation | `.opencode/command/retro.md` |

---

## 4. Skills to Create

### 4.1 `shape-up-methodology`

**File:** `.opencode/skills/shape-up/SKILL.md`

**Why:** Prometheus will plan without Shape Up discipline unless explicitly taught. Without it: no appetite enforcement, no struggling moment framing, no adversarial scope challenge, no rabbit holes, no no-gos. The planning conversation becomes freeform and produces underspecified pitches.

**Contents:** Port the existing Shape Ship `shape-up-methodology/SKILL.md` verbatim, plus:
- New project shaping phases (Phase 0 + Phase 1) as described in §2
- Hill chart semantics (0.0–0.5 uphill, 0.5–1.0 downhill, meaning of each transition)
- Scope decomposition rules (vertical slices, not horizontal layers)
- Scope JSON output requirements (Prometheus must produce both `.sisyphus/plans/[id].md` AND `cycles/[current]/scopes/[id].json`)
- Breadboard generation instructions (HTML files to `cycles/[current]/design/[scope-id]/breadboard.html`)

**Triggers:** Load when user invokes `/shape`, when Prometheus detects planning/product conversation.

---

### 4.2 `qa-criteria`

**File:** `.opencode/skills/qa-criteria/SKILL.md`

**Why:** OmO's `review-work` skill runs 5 parallel sub-agents but uses generic review criteria (goal verification, QA, security, code quality, context mining). It has no concept of pitch-level test scenarios, severity triage tied to scope JSON fields, or coverage against the specific no-gos and rabbit holes declared during shaping. Without this skill, QA finds generic issues rather than the specific ones that matter for this scope.

**Contents:** Port Shape Ship's `qa-criteria/SKILL.md` verbatim, plus:
- Instruction to pull `test_scenarios` from scope JSON and verify each one explicitly
- Instruction to verify `no_gos` were actually not built (scope creep check)
- Severity triage: 🔴 BLOCKING (pitch scenario fails, security vuln, verify.sh fails, crash), 🟡 SHOULD FIX (edge case, accessibility, missing test, perf), 🟢 MINOR (polish, non-critical)
- Design review: compare against `brand.md` tokens and approved mockups in `cycles/[current]/design/`
- Coverage heuristic: all pitch scenarios tested + happy path e2e + primary error states

**Triggers:** Load when user invokes `/qa`, when `review-work` skill is active for a scoped build.

---

### 4.3 `session-protocols`

**File:** `.opencode/skills/session-protocols/SKILL.md`

**Why:** OmO accumulates learnings in `.sisyphus/notepads/` per plan. This is session-scoped. Without explicit progress note discipline, there is no durable record of hill position changes, newly discovered tasks, or resolved unknowns — the information needed for the `/retro` command to do meaningful graduation. Atlas also needs to know how and when to update scope JSON fields.

**Contents:**
- Progress note format and location: `cycles/[current]/progress/[YYYY-MM-DD]-[scope-id]-[brief].md`
- Progress note fields: What I did, State (hill_position, unknowns resolved, tasks completed), Design decisions, Proposed doc updates, What's next, Flags
- Atlas scope JSON update protocol: update `hill_position`, `tasks[].status`, `unknowns[].resolved` + `resolution` as each task completes
- Compaction guidance: preserve scope ID, modified files, verify.sh status, learnings not yet written to `cycles/[current]/learnings/`
- Mirroring rule: at session end, mirror `.sisyphus/notepads/[plan]/learnings.md` additions into `cycles/[current]/learnings/conventions.md` or `gotchas.md` as appropriate

**Triggers:** Load at session start for any `/work` invocation.

---

### 4.4 `frontend-design`

**File:** `.opencode/skills/frontend-design/SKILL.md`

**Why:** OmO's built-in `frontend-ui-ux` skill teaches good UI aesthetics generically. It has no instruction to read `brand.md` tokens. Without this skill, UI implementation uses generic choices (Inter/Roboto, default colour palettes, predictable layouts) even when a project-specific design system exists.

**Contents:** Port Shape Ship's `frontend-design/SKILL.md` verbatim, plus:
- Mandatory first step: read `brand.md` before writing any UI code; if `brand.md` does not exist, pause and prompt user to run `/shape --brand`
- Supplement (not replace) OmO's `frontend-ui-ux` skill — load both
- Instruction to check approved mockups in `cycles/[current]/design/[scope-id]/` before implementing hero screens
- Empty/error/loading state requirements for every hero screen

**Triggers:** Load for any scope with `scope_type: "frontend"` or `"full-stack"` and `has_hero_screens: true`.

---

## 5. Commands to Create

### 5.1 `/shape`

**File:** `.opencode/command/shape.md`

**Why this command must exist:** Prometheus's default planning mode does not enforce appetite, struggling moments, adversarial scope challenge, no-gos, rabbit holes, or scope JSON output. Without a dedicated shape command, planning produces text plans that the `/work` pipeline cannot consume (it needs scope JSON with `test_scenarios`, `unknowns`, `architecture_decisions`). The command loads the `shape-up-methodology` skill and constrains Prometheus to the Shape Up interview arc.

**Modes:**
- `--new-project`: Phase 0 (vision) → Phase 1 (MVP) → Phase 2 (first pitch). Creates `product.md`, triggers `--brand`, produces `cycles/cycle-1/pitch.md` + scope JSONs.
- `--brand`: Design system creation only. Reads `product.md`, produces `brand.md`. No pitch.
- _(no flag)_: Standard next-feature pitch. Reads existing `product.md`. Produces `cycles/[current]/pitch.md` + scope JSONs.

**Key outputs (all modes except --brand):**
- `cycles/[current]/pitch.md` (using pitch template)
- One `cycles/[current]/scopes/[scope-id].json` per scope (using scope JSON schema from §6)
- `cycles/[current]/design/[scope-id]/breadboard.html` for each user-facing flow
- Updated `product.md` (new-project mode only)

**Checkpoints (standard mode, matching existing Shape Ship flow):**
1. After Problem + Appetite framing
2. After Solution + Breadboards + Architecture + Test Scenarios
3. After Adversarial Design Challenge (2.5)
4. After Pitch + Scope Decomposition (final sign-off)

**New-project mode checkpoints:**
1. After Phase 0 (product vision) — confirm product.md
2. After Phase 1 (MVP brief) — confirm MVP scope and explicit exclusions
3. Then standard checkpoints 2–4 above

---

### 5.2 `/work`

**File:** `.opencode/command/work.md`

**Why this command must exist:** OmO's default Prometheus → Atlas flow is appetite-unaware and scope-JSON-unaware. It will not load a scope JSON, update hill_position, write progress notes, run verify.sh, or produce a state that `/qa` and `/retro` can consume. The `/work` command constrains Atlas to work against a specific scope JSON and enforces the session protocol.

**Pipeline:**
1. **Session start:** Read AGENTS.md, product.md, brand.md, scope JSON (`cycles/[current]/scopes/[scope-id].json`), pitch.md, approved mockups, `cycles/[current]/learnings/`
2. **Route determination from scope JSON:**
   - `scope_type: "bug"` or all unknowns already resolved → lightweight (skip Prometheus re-planning; Atlas executes directly)
   - Any `architecture_decisions[].needs_spike: true` → spike route: Hephaestus timebox, produce validation proof, update `unknowns[].resolved`, do not write production code
   - All other types → full pipeline below
3. **Full pipeline:**
   - Prometheus reviews scope JSON and pitch.md — refines plan, does not re-shape
   - Atlas executes tasks sequentially, updating `tasks[].status` and `hill_position` in scope JSON after each task
   - Sisyphus-Junior implements; loads `frontend-design` skill if `has_hero_screens: true`
   - `verify.sh` runs after each implementation task (via tool.execute.after hook)
   - `review-work` skill runs post-implementation (loads `qa-criteria` skill)
4. **Session end:** Update scope JSON (hill_position, tasks, unknowns), write progress note to `cycles/[current]/progress/`, mirror learnings to `cycles/[current]/learnings/`
5. **Hill position semantics Atlas must follow:**
   - 0.0 → 0.3: First tasks complete, approach confirmed
   - 0.3 → 0.5: All unknowns resolved, approach fully clear (transition to downhill)
   - 0.5 → 0.8: Core implementation done
   - 0.8 → 1.0: Edge cases, tests, polish
   - 1.0: All tasks done, all test_scenarios status = "tested", verify.sh passes

---

### 5.3 `/qa`

**File:** `.opencode/command/qa.md`

**Why this command must exist (and must be independent):** OmO's `review-work` skill runs 5 parallel agents after implementation, within the same session context. This creates confirmation bias — the same agent that implemented the code reviews it, with full knowledge of the implementation approach. Shape Ship's design principle is that QA must happen in a **fresh session** that reads only the pitch, scope JSON, brand.md, and approved mockups. No build context. This isolation catches assumption gaps and scope drift that in-session review misses.

**Sacrifice acknowledged:** Running a fully isolated agent in OmO is less seamless than in Claude Code (no `isolation: "worktree"` equivalent). Mitigation: spawn a new Hephaestus instance with explicit system prompt restriction — "you have NOT seen the implementation; read only the listed artifacts."

**Pipeline (fresh agent context only):**
1. Read ONLY: scope JSON, pitch.md, brand.md, approved mockups in `cycles/[current]/design/[scope-id]/`
2. Run `verify.sh` — block if fails
3. Functional review: execute every `test_scenarios[]` entry from scope JSON; mark each `status: "tested"` or flag as failing
4. Hunt edge cases not in test_scenarios (especially around `unknowns[]` that were resolved during build)
5. Check `no_gos[]` — verify none were accidentally built
6. Design review (if `has_hero_screens: true`): compare hero screens against approved mockups + brand.md compliance
7. Security assessment: input validation, auth/access, data exposure, secrets, CORS
8. Write findings to `cycles/[current]/scopes/qa-[scope-id].md` with severity triage (🔴🟡🟢)
9. Return ship/block verdict

**QA findings document template:**
```markdown
# QA: [scope-id]
**Date:** [date]
**Verdict:** SHIP / BLOCK

## Findings
| Severity | Area | Description | Test Scenario |
|---|---|---|---|

## Test Scenario Coverage
| Scenario ID | Description | Result |
|---|---|---|

## No-Go Compliance
[Confirm each no-go was honoured]

## Design Compliance
[If applicable — brand.md and mockup comparison]

## Recommendations
```

---

### 5.4 `/retro`

**File:** `.opencode/command/retro.md`

**Why this command must exist:** OmO's `.sisyphus/notepads/` accumulates learnings per plan, but they stay there. Nothing graduates learnings into AGENTS.md, skills, verify.sh, or architecture.md at cycle end. Without a formal retro, the harness does not improve across cycles. Conventions discovered in cycle 1 are re-discovered in cycle 2. Gotchas repeat. The retro is what makes the process compound.

**Pipeline:**
1. **Gather:** Read `.sisyphus/notepads/*/learnings.md` + all `cycles/[current]/learnings/` files + all `cycles/[current]/progress/*.md` + all `cycles/[current]/scopes/qa-*.md`
2. **Summarise cycle:** Scopes completed, final hill positions, unknowns discovered during build vs during shaping, recurring themes
3. **Propose graduations — one proposal per item:**
   - Destination: AGENTS.md, a skill SKILL.md, verify.sh, architecture.md, brand.md, or `cycles/_seeds.md`
   - Include: exact diff/text, rationale, evidence from cycle (specific incident, not theory)
   - Bar: "Would a team starting fresh benefit from this?" — if no, don't propose
4. **🛑 STOP — Present all proposals before applying any.** Human approves, rejects, or modifies each.
5. **Apply approved changes:** One commit per file (allows reverting individual graduations)
6. **Write seeds file** (`cycles/_seeds.md`): conventions, gotchas, decisions to carry into next cycle. First `/work` of next cycle detects this file, promotes items, deletes it.
7. **Write retro summary** to `cycles/[current]/retro.md`: cycle summary, what went well/didn't, graduated/rejected items, seeds written

---

## 6. Data Structures

### 6.1 Scope JSON Schema (additions only — existing fields unchanged)

Add two new fields to the scope JSON schema:

```json
{
  "project_context": {
    "is_new_project": false,
    "is_mvp_scope": false,
    "cycle_number": 1,
    "mvp_rationale": null,
    "cycle_2_seeds": []
  }
}
```

**`is_new_project`:** True if this scope is from a `/shape --new-project` session. Tells `/work` to be conservative about scope expansion — MVP scopes should not grow.

**`is_mvp_scope`:** True if this scope is part of the explicitly defined MVP. QA will apply extra scrutiny to the single riskiest assumption declared during Phase 1.

**`cycle_number`:** Helps retro aggregate learnings across cycles and track which conventions emerged from early vs mature cycles.

**`mvp_rationale`:** (new-project only) One sentence: why this scope exists in the MVP and not cycle 2.

**`cycle_2_seeds`:** (new-project only) Things deliberately excluded from this scope that should become cycle 2 scopes.

### 6.2 Pitch Template Additions (new-project mode only)

Add to `pitch.md` template when `/shape --new-project` is used:

```markdown
## Product Vision Summary
[One paragraph from product.md — why this product exists]

## MVP Rationale
[Why this pitch is the right first slice. What assumption it validates.]

## Explicitly Not Cycle 1
[Things from the full vision that are deliberately cycle 2+]

## Cycle 2 Seeds
[Brief descriptions of what comes next, so future shaping has context]
```

### 6.3 AGENTS.md (replaces CLAUDE.md for OmO context injection)

OmO's transform hook auto-reads `AGENTS.md` and injects it into every session. Structure mirrors CLAUDE.md but is formatted for OmO's injection system:

```markdown
# AGENTS.md — [Project Name]

## Project
- Stack: [...]
- Repo: [...]

## Non-Functional Requirements
[...]

## Work Routing
- Scope work → /work with scope JSON
- Bug fix (root cause clear) → fix directly, write failing test, verify.sh, PR
- Complex bug (root cause unclear) → investigate, output findings, flag needs-shaping
- Spike (needs_spike: true in scope JSON) → Hephaestus timebox, validation proof only

## Git Protocol
- Branches: main (protected), feat/[scope-id], fix/[issue-number], spike/[scope-id]
- Commits: [scope-id] short description in every message
- PRs: one per scope, reference scope file, never force push to shared branches

## Model Routing Preferences
[See §7 — filled in with project's Ollama config]

## Architectural Constraints
[...]

## Design System
- brand.md: created via /shape --brand, updated during retro only
- Always load frontend-design skill for any scope_type frontend or full-stack
```

### 6.4 Cycles Directory (unchanged from Shape Ship)

```
cycles/
  _template/
  _example/
  _seeds.md                          (if exists — seeds from previous retro)
  [current]/
    cycle.json
    pitch.md
    learnings/
      conventions.md
      gotchas.md
      decisions.md
    design/
      [scope-id]/
        breadboard.html
        mockup-*.html                (generated during /work if has_hero_screens)
    progress/
      [YYYY-MM-DD]-[scope-id]-[brief].md
    scopes/
      [scope-id].json
      qa-[scope-id].md
    retro.md
```

---

## 7. Configuration

### 7.1 `.opencode/oh-my-openagent.jsonc`

```jsonc
{
  "$schema": "./oh-my-openagent-schema.json",

  // Shape Ship process integration
  "context_files": ["AGENTS.md", "product.md"],

  // verify.sh wired into stop hook
  "hooks": {
    "tool_execute_after": "./verify.sh"
  },

  // Category routing (see §8 for Ollama model assignments)
  "categories": {
    "planning": {
      "description": "Strategic planning, product shaping, interview conversations",
      "agents": ["prometheus", "metis"]
    },
    "orchestration": {
      "description": "Task decomposition, todo management, session coordination",
      "agents": ["atlas"]
    },
    "implementation": {
      "description": "Code writing, file editing, feature building",
      "agents": ["sisyphus-junior"]
    },
    "deep": {
      "description": "Spike investigations, complex architecture, autonomous research",
      "agents": ["hephaestus"]
    },
    "review": {
      "description": "Critical analysis, adversarial review, QA",
      "agents": ["momus"]
    },
    "research": {
      "description": "Documentation lookup, codebase exploration, library research",
      "agents": ["librarian", "explore"]
    },
    "quick": {
      "description": "Fast lookups, simple grep, short-context tasks",
      "agents": ["explore"]
    },
    "visual": {
      "description": "UI review, design comparison, mockup analysis",
      "agents": ["multimodal-looker"]
    }
  },

  // Disable Cubic if not configured (can re-enable when set up)
  "disabled_features": ["cubic"]
}
```

---

## 8. Sacrifices Acknowledged (Full Migration)

These are the process-level sacrifices from moving off Claude Code entirely, beyond the Ollama model quality ceiling:

| Sacrifice | Severity | Mitigation in this design |
|---|---|---|
| **QA session isolation** — review-work runs in-session; `/qa` command partially mitigates but OmO makes true fresh-session isolation harder | 🔴 High | `/qa` command spawns Hephaestus with explicit "no build context" system prompt restriction |
| **Plan Mode approval UI** — Claude Code renders plans as structured UI; OmO uses plain text Prometheus plans | 🟡 Medium | Prometheus checkpoint discipline in `/shape` command compensates; less polished UX |
| **`AskUserQuestion` structured UI** — multi-choice cards in Claude Code vs plain text questions | 🟡 Medium | Acceptable trade; Prometheus's conversational style works well |
| **IDE integration** — Claude Code has VS Code/JetBrains extensions; OpenCode is TUI only | 🟡 Medium | No mitigation — workflow change for IDE-first teams |
| **Appetite enforcement** — Prometheus won't hold to a time budget without shape-up skill discipline | 🟡 Medium | Shape-up skill + `/shape` command must make appetite a hard constraint, not a suggestion |
| **Breadboard fidelity** — Prometheus plans are text-based by default | 🟢 Low | Shape-up skill instructs Prometheus to generate HTML breadboard files |
| **`/ultrareview`** — Claude Code specific cloud review | 🟢 Low | review-work + Cubic approximates it |
| **Manual `/compact` control** | 🟢 Low | OmO's auto-compaction covers it; session-protocols skill sets tighter threshold |

---

## 9. Implementation Scopes (Ordered for Execution)

These are the scopes to build this harness. Each is a vertical slice that could ship independently.

### Scope 1: `omo-foundation` — Platform setup + AGENTS.md

- Install OmO, configure `.opencode/oh-my-openagent.jsonc`
- Create `AGENTS.md` (from CLAUDE.md + additions in §6.3)
- Wire `verify.sh` to OmO's stop hook
- Configure GitHub MCP in `.opencode/mcp.json`
- Set Ollama model routing (§8)
- **Done when:** `bunx oh-my-openagent doctor` passes; `verify.sh` runs on agent stop; AGENTS.md injected into sessions

### Scope 2: `omo-skills` — Four skill files

- Create `.opencode/skills/shape-up/SKILL.md` (§4.1)
- Create `.opencode/skills/qa-criteria/SKILL.md` (§4.2)
- Create `.opencode/skills/session-protocols/SKILL.md` (§4.3)
- Create `.opencode/skills/frontend-design/SKILL.md` (§4.4)
- **Done when:** Skills load correctly in OmO; shape-up skill visible to Prometheus; qa-criteria visible to review-work

### Scope 3: `omo-commands` — Four command files

- Create `.opencode/command/shape.md` — all three modes (§5.1)
- Create `.opencode/command/work.md` (§5.2)
- Create `.opencode/command/qa.md` (§5.3)
- Create `.opencode/command/retro.md` (§5.4)
- **Done when:** All commands invocable; `/shape --new-project` runs Phase 0 → 1 → 2; `/work` updates scope JSON; `/qa` runs in isolated context; `/retro` proposes graduations before applying

### Scope 4: `omo-data-structures` — Schema + templates

- Update scope JSON template with `project_context` fields (§6.1)
- Add new-project sections to pitch.md template (§6.2)
- Create cycle template for OmO context (mirrors Shape Ship _template with OmO-specific notes)
- **Done when:** `/shape --new-project` produces scope JSON with all fields; pitch.md includes MVP rationale section

### Scope 5: `omo-validation` — End-to-end test cycle

- Run `/shape --new-project` on a test product idea
- Run `/work` on the resulting scope
- Run `/qa` on the completed scope
- Run `/retro` at cycle end
- Verify all artifacts land in correct locations, scope JSON is updated correctly, verify.sh fires correctly
- **Done when:** Full cycle completes without manual intervention for structural steps; findings documented in `cycles/cycle-1/retro.md`

---

## Appendix: Key File Locations After Migration

```
.opencode/
  oh-my-openagent.jsonc       # OmO config + model routing
  mcp.json                    # GitHub MCP + other MCP servers
  skills/
    shape-up/SKILL.md
    qa-criteria/SKILL.md
    session-protocols/SKILL.md
    frontend-design/SKILL.md
  command/
    shape.md
    work.md
    qa.md
    retro.md

.sisyphus/                    # OmO runtime (gitignored)
  plans/
  notepads/

AGENTS.md                     # OmO context injection (replaces CLAUDE.md role)
CLAUDE.md                     # Keep for human reference + non-OmO tools
product.md
brand.md
architecture.md
verify.sh

cycles/                       # Unchanged from Shape Ship
  _template/
  _seeds.md
  [current]/
```