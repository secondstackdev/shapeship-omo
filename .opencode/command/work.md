# /work — Build a Shaped Scope

> Loads the `work-orchestration` skill and executes the shaped scope through the build pipeline.

## Pre-Flight Checklist

Before starting work:
1. Read `AGENTS.md` — stack, NFRs, constraints, git protocol
2. Read `product.md` — vision and users
3. Read `brand.md` — design tokens (if UI work)
4. Read `architecture.md` — system principles
5. Read scope JSON at `cycles/[current]/scopes/[scope-id].json`
6. Read `cycles/[current]/pitch.md` — the shaped pitch
7. Check for existing mockups at `cycles/[current]/design/[scope-id]/`
8. Read previous progress notes for this scope
9. Read `cycles/[current]/learnings/` — conventions, gotchas, decisions
10. Check context level — if >60%, recommend fresh session

Load the `work-orchestration` skill, then follow its pipeline based on route determination below.

## Route Determination

Based on scope JSON fields:

| Condition | Route | Pipeline |
|-----------|-------|----------|
| `scope_type: "bug"` AND root cause clear | **Lightweight** | Fix directly → test → verify.sh → commit → PR |
| `needs_spike: true` in any unknown | **Spike** | Explore → validation proof → update scope. NO production code. |
| All other scopes | **Full Pipeline** | Explore → CP1 → Plan → CP2 → Review → CP3 → Implement → Verify → CP4 |

## Full Pipeline

### Step 1: Explore

**Spawn:** Explore agent (category: `explore`)

**Prompt must include:**
- Scope ID and description from scope JSON
- Directories most likely affected (from pitch)
- Specific questions: patterns, conventions, files, tests, libraries
- `cycles/[current]/learnings/` — conventions, gotchas, decisions

**Wait for completion.** Read findings.

🛑 CHECKPOINT 1: Present research findings. Wait for human confirmation before proceeding.

### Step 2: Plan

**Assign:** Deep agent (category: `deep`) in planning mode

Writes an implementation plan. NO code. Plan includes:
- Files to create/modify
- Data model changes
- API shape
- Component structure
- Test approach
- Dependencies and integration points

### Step 3: Review Plan (Oracle)

**Spawn:** Oracle agent (category: `oracle`)

Review dimensions:
1. Appetite fit — does this plan fit within the scope's appetite?
2. Architecture soundness — does it follow architecture.md?
3. Integration risks — are dependencies realistic?
4. Simplicity — is this the simplest approach?
5. Hidden dependencies — what are we missing?
6. Scope boundary — is anything creeping beyond the scope JSON?

**Verdict:** GO / GO WITH CHANGES / NO-GO

🛑 CHECKPOINT 2 + CP3: Present plan and oracle review. Wait for human confirmation.

### Step 4: Mockup (if scope has hero screens)

If `scope_type` is `frontend` or `full-stack` AND scope JSON has `has_hero_screens: true`:

1. Load `frontend-design` skill
2. Read `brand.md` for design tokens
3. Generate 2-3 mockup variants for each hero screen
4. Present all variants to user

🛑 CHECKPOINT 3.5: User selects one variant per hero screen. This is the approved mockup.

### Step 5: Implement

**Assign:** Deep agent (category: `deep`) or visual-engineering for UI-heavy scopes

Implementation rules:
- NEVER push to remote
- NEVER edit AGENTS.md or brand.md during implementation
- NEVER skip git hooks
- NEVER modify files outside scope directories without flagging
- Run `./verify.sh` after each significant change
- Flag deviations from the approved plan immediately
- Update scope JSON `hill_position` as tasks complete:
  - 0.0 → 0.3: First tasks complete, approach confirmed
  - 0.3 → 0.5: All unknowns resolved, approach fully clear (uphill→downhill transition)
  - 0.5 → 0.8: Core implementation done
  - 0.8 → 1.0: Edge cases, tests, polish
  - 1.0: All tasks done, all test_scenarios tested, verify.sh passes

### Step 6: Verify

Run verification:
1. `./verify.sh` — all checks must pass
2. LSP diagnostics on all changed files
3. Test suite passes
4. All `test_scenarios[]` from scope JSON are tested and pass

If any step fails: fix → re-verify. Do NOT proceed to `/qa` with failing verification.

🛑 CHECKPOINT 4: Present verification results. Ask: "Ready for /qa?"

## Lightweight Pipeline (Bug Fix)

1. Write a failing test that reproduces the bug
2. Fix the bug
3. Run `./verify.sh`
4. Commit: `[scope-id] fix: [description]`
5. Open PR

No oracle review needed for clear bug fixes.

## Spike Pipeline

1. Explore the unknown (Hephaestus category for autonomous research)
2. Produce a validation proof or disproof
3. Update scope JSON: mark unknown as resolved or escalated
4. Do NOT write production code during spikes
5. Report findings: what was validated, what's still unknown, recommended path

## Session End Protocol

At the end of every `/work` session:
1. Write progress note to `cycles/[current]/progress/[YYYY-MM-DD]-[scope-id]-[brief].md`
2. Update scope JSON: `hill_position`, `tasks[].status`, `unknowns[].resolved`
3. Mirror learnings from `.sisyphus/notepads/` to `cycles/[current]/learnings/`
4. If context >60%, recommend fresh session