# Work Orchestration

## What This Skill Teaches

How to execute the `/work` command: reading a scope JSON, orchestrating the explore → oracle → implement → verify pipeline, enforcing human checkpoints, and maintaining scope state throughout.

Without it: Sisyphus skips steps, misses checkpoints, or implements against unreviewed plans.

---

## Pre-Flight Checklist

Before starting `/work`:

1. [ ] Read `AGENTS.md` — stack, NFRs, constraints, git protocol
2. [ ] Read `product.md` — vision and users
3. [ ] Read `brand.md` — design tokens (if UI work)
4. [ ] Read `architecture.md` — system principles
5. [ ] Read scope JSON at `cycles/[current]/scopes/[scope-id].json`
6. [ ] Read `cycles/[current]/pitch.md` — the shaped pitch
7. [ ] Check for existing mockups at `cycles/[current]/design/[scope-id]/`
8. [ ] Read previous progress notes for this scope
9. [ ] Read `cycles/[current]/learnings/` — conventions, gotchas, decisions
10. [ ] Check context level — if >60%, recommend fresh session

---

## Routing Decision

Based on scope JSON:

| Condition | Route | Pipeline |
|-----------|-------|----------|
| `scope_type: "bug"` AND root cause clear | **Lightweight** | Fix directly → test → verify.sh → commit → PR |
| `needs_spike: true` | **Spike** | Explore agent only → validation proof → update scope JSON |
| All other scopes | **Full Pipeline** | Explore → checkpoint → Plan → checkpoint → Review Plan → checkpoint → Implement → verify → checkpoint |

---

## Implementer: Two Modes

The **implementer** agent wears two hats during `/work`:

1. **Planner** (Step 2): Writes the implementation plan. Read-only + write plan document. No code.
2. **Builder** (Step 5): Executes the approved plan. Writes code, tests, commits.

This separation forces thinking before coding and gives the reviewer a concrete plan to challenge.

---

## Full Pipeline: Step by Step

### Step 1: Explore (Researcher)

**Spawn:** `task(category="explore", run_in_background=true)`

**Prompt must include:**
- Scope ID and description
- Directories most likely affected (from pitch)
- Specific questions to answer:
  - What patterns exist in the codebase?
  - What conventions should the implementer follow?
  - What files will need to change?
  - Are there existing tests to extend?
  - What libraries/frameworks are used?

**Wait for completion.** Read findings carefully.

**Output format expected:**
```
## Research Findings: [scope-id]

### Affected Files
- [file paths]

### Patterns to Follow
- [conventions]

### Test Patterns
- [how tests are structured]

### Risks
- [potential issues]

### Unknowns to Resolve
- [what still needs investigation]
```

---

### 🛑 CHECKPOINT 1 — Human Review

Present summary to human:
- "Research complete. Here's what was found: [2-3 sentence summary]"
- "Key risks: [list]"
- "Any concerns before planning?"

**Wait for explicit confirmation before proceeding.**

Do not proceed if human has concerns. Address them first.

---

### Step 2: Plan (Implementer — Planning Mode)

**Spawn:** `task(category="deep", run_in_background=false)` or `task(category="visual-engineering", run_in_background=false)` for UI scopes

**Prompt must include:**
- Scope JSON (full content)
- Research findings from Step 1
- Pitch.md (relevant sections)
- AGENTS.md (stack, constraints)
- architecture.md
- brand.md (if UI work)

**Instructions for implementer:**
- Do NOT write implementation code yet
- Write an implementation plan document: `cycles/[current]/progress/[scope-id]-plan.md`
- Break the scope into concrete implementation steps
- Identify files to create/modify
- Note any unknowns that need resolution before implementation
- Include test strategy
- Flag any deviations from the scope JSON

**Output format:**
```markdown
# Implementation Plan: [scope-id]

## Approach
[High-level approach]

## Files to Create
- [file paths]

## Files to Modify
- [file paths]

## Implementation Steps
1. [step 1]
2. [step 2]

## Test Strategy
- [how to test]

## Unknowns
- [what still needs figuring out]

## Deviations from Scope
- [anything different from the scope JSON]
```

---

### 🛑 CHECKPOINT 2 — Human Review (Plan)

Present plan to human:
- "Implementation plan complete. Here's the approach: [2-3 sentence summary]"
- "Files affected: [count]"
- "Key unknowns: [list]"
- "Any concerns before review?"

**Wait for explicit confirmation before proceeding.**

---

### Step 3: Review Plan (Architecture Reviewer)

**Spawn:** `task(subagent_type="oracle", run_in_background=true)`

**Prompt must include:**
- Implementation plan from Step 2
- Scope JSON (full content)
- Research findings from Step 1
- AGENTS.md (constraints section)
- architecture.md

**Review checklist:**
- Does the plan fit the appetite?
- Are the architecture decisions sound?
- Are there integration risks not captured?
- Is the approach simpler than alternatives?
- Are there hidden dependencies?
- Would you approve this plan?

**Wait for completion.** Read verdict carefully.

**Verdict options:**
- **GO** — proceed to implementation
- **GO WITH CHANGES** — adjust plan first
- **NO-GO** — plan needs rework or scope needs reshaping

---

### 🛑 CHECKPOINT 3 — Human Review (Plan Verdict)

Present reviewer verdict:
- If GO: "Plan review passed. Proceed to implementation?"
- If GO WITH CHANGES: "Reviewer suggests: [changes]. Approve adjustments?"
- If NO-GO: "Reviewer found blockers: [concerns]. Rework plan?"

**Wait for explicit confirmation before proceeding.**

---

### Step 4: Mockup Generation (Conditional)

**Only if:** `has_hero_screens: true` AND `mockup_status != "approved"`

Generate 2-3 HTML mockup variants:
- `cycles/[current]/design/[scope-id]/mockup-v1.html`
- `cycles/[current]/design/[scope-id]/mockup-v2.html`
- `cycles/[current]/design/[scope-id]/mockup-v3.html`

**Requirements:**
- Use `brand.md` tokens (colours, typography, spacing)
- Load `frontend-design` skill for UI quality
- Vary layout, emphasis, interaction approach
- Include empty, error, loading states

**Save approved design as:** `cycles/[current]/design/[scope-id]/mockup-approved.html`

**Update scope JSON:** `mockup_status: "approved"`

---

### 🛑 CHECKPOINT 3.5 — Human Review (Mockups)

Present all variants:
- Describe design rationale for each
- Ask human to select one or describe combination
- Wait for selection before proceeding

---

### Step 5: Implement

**Spawn:** `task(category="deep", run_in_background=false)` for backend/algorithm scopes
**Spawn:** `task(category="visual-engineering", run_in_background=false)` for UI-heavy scopes

**Prompt must include:**
- Scope JSON (full content)
- Research findings (patterns, conventions)
- Approved implementation plan from Step 2
- Reviewer verdict and adjustments from Step 3
- Pitch.md (relevant sections)
- AGENTS.md (stack, constraints, git protocol)
- brand.md (if UI work)
- Path to approved mockup (if hero screens)
- Path to breadboard (if exists)

**Must instruct implementer:**
- Follow the approved plan
- Follow existing patterns from research
- Write tests alongside code
- Commit frequently with scope-prefixed messages
- Run `./verify.sh` before declaring complete
- Note proposed learnings
- NEVER edit AGENTS.md or brand.md directly
- NEVER push to remote

---

### Step 6: Verify

**Run:** `./verify.sh`

**Run:** `lsp_diagnostics` on all changed files

**Run:** Relevant tests

**If verify fails:**
1. Read failure output
2. Spawn fix task: `task(category="quick", run_in_background=false)` for simple fixes
3. Or return to implementer if structural
4. Re-verify after fix

**If verify passes:**
- Update scope JSON: `status: "ready-for-qa"`, `hill_position: 1.0`
- Write progress note

---

### 🛑 CHECKPOINT 4 — Human Review (Ready for QA)

Present verification results:
- "Implementation complete. Verification passed."
- "Hill position: 1.0 (all tasks done)"
- "Ready for `/qa` in fresh session?"

**Wait for explicit confirmation before proceeding.**

---

## Lightweight Route (Bug Fixes)

**Skip:** Explore, Oracle, Mockups

**Steps:**
1. Understand issue — reproduce, trace root cause
2. Write failing test
3. Fix bug — test must pass
4. Run `./verify.sh` — must pass
5. Commit: `[fix-NNN] description`
6. Open PR

**If root cause is structural:**
- Stop fixing
- Comment on issue: finding + `needs-shaping` label
- Do not patch over structural problems

---

## Spike Route

**Spawn:** `task(category="deep", run_in_background=true)` — investigation only

**Focus:**
- Specific unknown from scope JSON
- Produce validation proof OR clear report of why approach won't work

**Update scope JSON after spike:**
- `needs_spike: false`
- Add findings to `unknowns[].resolution`
- Flag for human review before implementation

---

## Session End Protocol

1. **Update scope JSON:**
   - `hill_position` — where are we?
   - `tasks[].status` — what's done?
   - `unknowns[].resolved` + `resolution` — what's known now?

2. **Write progress note:**
   ```
   cycles/[current]/progress/[YYYY-MM-DD]-[scope-id]-[brief].md
   ```

3. **Propose learnings:**
   - Patterns → `conventions.md`
   - Traps → `gotchas.md`
   - Decisions → `decisions.md`

4. **Commit work:**
   - Scope-prefixed messages: `[scope-id] description`
   - One commit per logical change

---

## Important Principles

- **Checkpoints are real gates.** Never proceed without human confirmation.
- **Scope boundaries are sacred.** If implementer discovers scope needs to split, surface to human. Don't change silently.
- **The implementer cannot push.** Pushing and merging are human responsibilities.
- **Verification is non-negotiable.** Every scope must pass verify.sh before QA.
- **Learnings accumulate.** Every scope teaches something. Write it down.

---

## Triggers

Load this skill when:
- User invokes `/work [scope-id]`
- Sisyphus detects implementation work on a shaped scope
