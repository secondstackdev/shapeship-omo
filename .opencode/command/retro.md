# /retro — Cycle Retrospective & Graduation

> Loads the `retro-orchestration` skill. Graduates learnings into project config so the next cycle starts smarter.

## Pre-Flight Checklist

1. [ ] Confirm all scopes are complete (`status: "qa-done"` or `"shipped"`)
2. [ ] Confirm all QA findings are documented
3. [ ] Read all `cycles/[current]/progress/*.md` notes
4. [ ] Read all `cycles/[current]/learnings/` files
5. [ ] Read all `cycles/[current]/scopes/qa-*.md` files
6. [ ] Check `.sisyphus/notepads/` for plan learnings
7. [ ] Read `cycles/[current]/pitch.md`

Load the `retro-orchestration` skill, then follow the pipeline below.

## Retro Pipeline

### Step 1: Gather

Read all cycle artifacts:
- All progress notes (`cycles/[current]/progress/*.md`)
- All QA findings (`cycles/[current]/scopes/qa-*.md`)
- All learnings files (`cycles/[current]/learnings/`)
- All `.sisyphus/notepads/*/learnings.md` (OmO plan learnings)
- The pitch (`cycles/[current]/pitch.md`)
- Scope JSONs (`cycles/[current]/scopes/*.json`) — check final hill positions

### Step 2: Summarise

Write a cycle summary:
- Scopes completed vs. planned
- Final hill positions for each scope
- Unknowns discovered during build vs. during shaping (how many were surprises?)
- Recurring themes across progress notes and QA findings
- What worked well, what didn't, what surprised us

### Step 3: Propose Graduations

For each proposed graduation, provide:

1. **What:** The specific change (exact text or diff)
2. **Where:** Destination file (AGENTS.md, a skill SKILL.md, verify.sh, architecture.md, brand.md, or `cycles/_seeds.md`)
3. **Why:** Rationale — what cycle incident provoked this?
4. **Evidence:** Quote the specific progress note, QA finding, or gotcha that justifies it
5. **Bar test:** "Would a team starting fresh benefit from this?" If no, don't propose it.

Graduation destinations:
- **AGENTS.md** — New conventions, constraints, routing rules
- **shape-up/SKILL.md** — Process improvements
- **work-orchestration/SKILL.md** — Pipeline adjustments
- **qa-criteria/SKILL.md** — New QA checks discovered during review
- **session-protocols/SKILL.md** — Progress note format improvements
- **frontend-design/SKILL.md** — New design anti-patterns
- **verify.sh** — New verification steps
- **architecture.md** — New architectural decisions
- **brand.md** — Design system updates (ONLY during retro, never mid-cycle)
- **cycles/_seeds.md** — Conventions/gotchas to carry into next cycle

### Step 4: 🛑 STOP — Present All Proposals

Present every graduation proposal before applying ANY changes.

The human must approve, reject, or modify each proposal individually.

Do NOT touch any files until the human has reviewed all proposals.

### Step 5: Apply Approved Changes

- One commit per file (allows reverting individual graduations)
- Update the destination file with the approved change
- Commit message: `[retro] graduate: [brief description]`

### Step 6: Write Seeds File

Write `cycles/_seeds.md` with:
- Conventions to carry into next cycle
- Gotchas to remember
- Decisions to maintain
- Things that should have been in AGENTS.md from the start

The first `/work` of the next cycle will detect this file, promote items, and delete it.

### Step 7: Write Retro Summary

Write `cycles/[current]/retro.md` with:
- Cycle summary (what was built, what was learned)
- What went well
- What didn't go well
- Graduated items (with commit refs)
- Rejected proposals (and why)
- Seeds written for next cycle

### Step 8: Update Cycle Status

Update `cycles/[current]/cycle.json`: set `status` to `"completed"`, set `end_date`.

## After /retro

Tell the user:
"Retrospective complete. Graduations applied, seeds written.
Next steps:
- Run `/shape` to define the next cycle's pitch
- Or continue with a new scope in the current cycle"