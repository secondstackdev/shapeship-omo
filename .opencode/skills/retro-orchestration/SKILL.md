# Retro Orchestration

## What This Skill Teaches

How to execute the `/retro` command: gathering cycle learnings, proposing concrete improvements to project configuration, and graduating knowledge across cycles.

Without it: conventions discovered in cycle 1 are re-discovered in cycle 2. Gotchas repeat. The process does not compound.

---

## Pre-Flight Checklist

Before starting `/retro`:

1. [ ] Confirm all scopes are complete (status: "qa-done" or "shipped")
2. [ ] Confirm all QA findings are documented
3. [ ] Read all `cycles/[current]/progress/*.md` notes
4. [ ] Read all `cycles/[current]/learnings/` files
5. [ ] Read all `cycles/[current]/scopes/qa-*.md` files
6. [ ] Check `.sisyphus/notepads/` for plan learnings
7. [ ] Read `cycles/[current]/pitch.md`

---

## Retro Pipeline

### Step 1: Gather

**Read all cycle artifacts:**

```bash
# Progress notes
cycles/[current]/progress/*.md

# Learnings
cycles/[current]/learnings/conventions.md
cycles/[current]/learnings/gotchas.md
cycles/[current]/learnings/decisions.md

# QA findings
cycles/[current]/scopes/qa-*.md

# Plan notepads (if exist)
.sisyphus/notepads/*/learnings.md
```

**Extract themes:**
- What patterns worked well?
- What traps caught us repeatedly?
- What decisions slowed us down?
- What QA issues kept recurring?

---

### Step 2: Summarize Cycle

**Write cycle summary:**

```markdown
# Cycle Summary: [cycle-name]

## Scopes
| Scope | Appetite | Actual | Status | Hill Position |
|---|---|---|---|---|

## Themes
### What worked well
- [Pattern/approach that succeeded]

### What didn't work
- [Trap/approach that failed]

### Unknowns resolved
- [What we learned]

### Unknowns discovered
- [New questions that emerged]
```

---

### Step 3: Propose Graduations

For each theme, ask: **"Would a team starting fresh benefit from this?"**

If yes, propose a graduation:

**Proposal format:**
```
**Source:** [specific incident from cycle — not theory]
**Proposal:** [exact text/diff to add]
**Destination:** [AGENTS.md / skill / verify.sh / architecture.md / brand.md]
**Rationale:** [why this helps]
```

**Possible destinations:**

| Destination | What to add |
|---|---|
| `AGENTS.md` | New constraints, git protocol changes, work routing rules |
| `shape-up/SKILL.md` | New shaping rules, updated schema |
| `qa-criteria/SKILL.md` | New severity criteria, coverage checks |
| `session-protocols/SKILL.md` | New progress note fields, update protocols |
| `frontend-design/SKILL.md` | New component patterns, state requirements |
| `verify.sh` | New verification steps |
| `architecture.md` | New system principles, tech decisions |
| `brand.md` | New tokens, patterns |
| `cycles/_seeds.md` | Conventions/gotchas for next cycle |

---

### 🛑 CHECKPOINT — Human Review

**Present ALL proposals before applying ANY.**

Format:
```
## Proposed Graduations ([N] items)

### 1. [Destination]: [Brief description]
**Source:** [incident]
**Change:** [exact diff]
**Rationale:** [why]

[Approve / Reject / Modify?]
```

**Wait for human decision on each proposal.**

Do not apply any change without explicit approval.

---

### Step 4: Apply Approved Changes

**One commit per file:**
```bash
git add [file]
git commit -m "[retro] Update [destination] from cycle [N] learnings

- [what changed]
- Source: [specific incident]"
```

**Why one commit per file:**
- Allows reverting individual graduations
- Clear git history of what changed and why
- Easier to cherry-pick for other projects

---

### Step 5: Write Seeds

**File:** `cycles/_seeds.md`

```markdown
# Seeds for Next Cycle
**From:** [cycle-name] retro
**Date:** [YYYY-MM-DD]

## Conventions
- [Pattern to carry forward]

## Gotchas
- [Trap to warn about]

## Decisions
- [Decision with rationale]

## Open Questions
- [Questions for next cycle]
```

**These seeds are promoted by the first `/work` of next cycle.**

---

### Step 6: Write Retro Summary

**File:** `cycles/[current]/retro.md`

```markdown
# Retro: [cycle-name]
**Date:** [YYYY-MM-DD]

## Summary
[What was the cycle about? What got built?]

## Scopes Completed
| Scope | Hill Position | Status |
|---|---|---|

## What Went Well
- [Item 1]
- [Item 2]

## What Didn't Go Well
- [Item 1]
- [Item 2]

## Graduated Items
| Item | Destination | Rationale |
|---|---|---|

## Rejected Items
| Item | Reason |
|---|---|

## Seeds for Next Cycle
[What we're carrying forward]

## Metrics
- Scopes planned: [N]
- Scopes shipped: [N]
- Average hill position at ship: [N]
- QA blockers found: [N]
- Learnings documented: [N]
```

---

### Step 7: Update Cycle Status

**In `cycles/[current]/cycle.json`:**
```json
{
  "status": "completed",
  "completed_date": "YYYY-MM-DD"
}
```

---

## Important Principles

- **Explicit consent for every change.** Never silently update config files.
- **Evidence from cycle, not theory.** Proposals must reference specific incidents.
- **Would a fresh team benefit?** If no, don't propose it.
- **One commit per file.** Atomic, reversible graduations.
- **Retro is what makes the process compound.** Without it, cycle 1 learnings are lost in cycle 2.

---

## Triggers

Load this skill when:
- User invokes `/retro`
- All cycle scopes are complete
- End of cycle detected
