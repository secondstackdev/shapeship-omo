# Session Protocols

## What This Skill Teaches

How to maintain durable records of work progress, update scope JSON state, and manage context across sessions. OhMyOpenCode accumulates learnings in `.sisyphus/notepads/` per plan — this skill ensures those learnings graduate into cycle-level knowledge.

Without it: hill positions change without record, newly discovered tasks are lost, resolved unknowns are forgotten, and `/retro` has nothing to work with.

---

## Progress Notes

### Format

File: `cycles/[current]/progress/[YYYY-MM-DD]-[scope-id]-[brief-description].md`

Template:
```markdown
# Progress: [scope-id] — [brief description]
**Date:** [YYYY-MM-DD]
**Session:** [session identifier]

## What I Did
- [Concrete list of work completed]

## State
- **Hill position:** [0.0–1.0]
- **Unknowns resolved:** [list]
- **Tasks completed:** [list]
- **New tasks discovered:** [list]

## Design Decisions
- [Any architectural or UX decisions made]

## Proposed Doc Updates
- [Updates to AGENTS.md, skills, or verify.sh suggested]

## What's Next
- [Next task to tackle]

## Flags
- [Anything requiring human attention]
```

### Rules

- Write a progress note at the end of every session
- Append-only — never edit previous notes
- If scope JSON was updated, note which fields changed
- Include specific file paths modified, not just descriptions

---

## Scope JSON Updates

Update the scope JSON continuously as work progresses:

**When a task completes:**
- Set `tasks[].status` to `"done"`
- Update `hill_position` if the task moved the needle

**When an unknown resolves:**
- Set `unknowns[].resolved` to `true`
- Fill in `unknowns[].resolution`
- Update `hill_position` if this was a blocker

**When new unknowns emerge:**
- Add to `unknowns[]` with `resolved: false`
- Set `risk` appropriately

**When new tasks are discovered:**
- Add to `tasks[]` with `status: "not-started"`
- Estimate `hill_impact`

**When the scope needs to split:**
- Do NOT modify scope boundaries silently
- Flag to human: "Scope [id] has grown beyond appetite. Propose split into [id-a] and [id-b]."

---

## Context Compaction

When context exceeds 60%:
1. Preserve: current scope ID, all files modified this session, verify.sh status, unwritten learnings
2. Write progress note before compaction
3. After compaction, read scope JSON and latest progress note to reconstruct state

---

## Learnings Mirroring

OhMyOpenCode accumulates learnings in `.sisyphus/notepads/[plan]/learnings.md`. At session end:

1. Read the plan's learnings file
2. Mirror relevant items into cycle learnings:
   - **Patterns** → `cycles/[current]/learnings/conventions.md`
   - **Traps** → `cycles/[current]/learnings/gotchas.md`
   - **Decisions** → `cycles/[current]/learnings/decisions.md`
3. Append with date and scope ID — never overwrite

This ensures cycle-level knowledge accumulation even when sessions are plan-scoped.

---

## Triggers

Load this skill at session start for any `/work` invocation.
