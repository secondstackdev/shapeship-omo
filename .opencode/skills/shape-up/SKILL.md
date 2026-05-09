# Shape Up Methodology

## What This Skill Teaches

Shape Up is Basecamp's product development framework. This skill ensures planning conversations produce shaped pitches with appetite enforcement, struggling moment framing, adversarial scope challenge, no-gos, rabbit holes, and structured scope JSON output.

Without it: planning produces text plans that `/work` cannot consume — no test scenarios, no unknowns, no architecture decisions, no scope boundaries.

---

## Core Concepts

### Appetite

The time budget for a pitch. Not an estimate — a constraint. Standard appetites:
- **Small batch:** 1-2 weeks
- **Big batch:** 6 weeks

If a scope doesn't fit the appetite, it gets reshaped or split — never squeezed in.

### Struggling Moment

The specific situation where a user feels pain. Not a persona, not a user story — a moment. Example: "A freelancer has finished a project and needs to send an invoice, but they've never done it before and don't know what to include."

Every pitch must articulate the struggling moment before proposing a solution.

### Hill Chart

Tracks scope progress on two phases:
- **Uphill (0.0–0.5):** Figuring out the approach. High uncertainty. Research, spikes, architecture decisions.
- **Downhill (0.5–1.0):** Execution is known. Lower uncertainty. Implementation, testing, polish.

The transition from uphill to downhill is the most important signal. It means "we know how to build this."

### Scope Decomposition Rules

- **Vertical slices, not horizontal layers.** A scope is a user-facing feature slice, not "backend" or "frontend."
- **Independent deployable.** Each scope should be shippable on its own.
- **Fits appetite.** If it doesn't fit, split it.

---

## Shaping Process

### Standard Mode (Next Feature)

Three phases with human checkpoints:

**Phase A — Problem, Appetite, Viability**
1. Articulate the struggling moment
2. Set appetite (1-2 weeks or 6 weeks)
3. Viability challenge: does this align with product strategy? Is now the right time?

**🛑 CHECKPOINT 1** — Human confirms problem + appetite before proceeding.

**Phase B — Solution, Breadboards, Architecture, Test Scenarios**
1. Sketch the solution at the right level of abstraction (not wireframes, not specs — fat marker sketches)
2. Generate HTML breadboard files for user-facing flows: `cycles/[current]/design/[scope-id]/breadboard.html`
3. Identify architecture decisions needed
4. Write test scenarios: "When [situation], then [outcome]"
5. Identify rabbit holes (tricky areas that could blow the appetite)
6. Declare no-gos (things explicitly not in scope)

**🛑 CHECKPOINT 2** — Human reviews solution + breadboards before proceeding.

**Phase C — Pitch, Scope Decomposition**
1. Write pitch.md with all sections
2. Decompose into scope JSON files (see schema below)
3. Each scope gets: tasks, unknowns, test_scenarios, architecture_decisions, no_gos, rabbit_holes

**🛑 CHECKPOINT 3** — Human approves pitch + scopes before any `/work` begins.

### New Project Mode (`--new-project`)

For products without existing `product.md`:

**Phase 0 — Product Vision** (no appetite constraint)
1. Interview: What is this product? Who is it for? What's the full potential?
2. Identify all user types and their struggling moments
3. Map competitive landscape
4. Identify riskiest assumptions

Output: Rich `product.md` with vision, user types, success outcomes, strategic context, riskiest assumptions.

**Phase 1 — MVP Identification**
1. Compress vision into minimum viable expression
2. Test: would this alone make someone switch from their workaround?
3. Explicitly declare what's NOT in v1
4. Identify which riskiest assumption the MVP validates

Output: MVP brief — one-paragraph description, excluded features list, assumption being validated.

**Phase 2 — First Pitch**
1. Apply 6-week appetite to MVP brief
2. Run standard Phase B + C
3. Add to pitch.md: MVP Rationale section, Cycle 2 Seeds section

**🛑 CHECKPOINT 2.5 — Adversarial Design Challenge**
Before scope decomposition, challenge the design:
- Can we solve this with half the UI?
- What integration points are we underestimating?
- Are we being honest about scope, or optimism-biased?
- What would a future PM regret about this design?
- Does this architecture decision close doors we might need open?

### Brand Mode (`--brand`)

Design system creation only. Reads `product.md`, produces `brand.md`. No pitch.

---

## Scope JSON Schema

Every scope produces a JSON file at `cycles/[current]/scopes/[scope-id].json`:

```json
{
  "id": "scope-id",
  "title": "Human-readable title",
  "description": "What this scope builds",
  "scope_type": "frontend|backend|full-stack|infra|bug|spike",
  "status": "shaped|in-progress|ready-for-qa|qa-done|shipped",
  "hill_position": 0.0,
  "appetite_weeks": 2,
  
  "project_context": {
    "is_new_project": false,
    "is_mvp_scope": false,
    "cycle_number": 1,
    "mvp_rationale": null,
    "cycle_2_seeds": []
  },

  "tasks": [
    {
      "id": "task-1",
      "description": "What to build",
      "status": "not-started|in-progress|done",
      "hill_impact": 0.1
    }
  ],

  "unknowns": [
    {
      "id": "unknown-1",
      "description": "What we don't know",
      "resolved": false,
      "resolution": null,
      "risk": "low|medium|high"
    }
  ],

  "test_scenarios": [
    {
      "id": "scenario-1",
      "description": "When [situation], then [outcome]",
      "priority": "critical|high|medium|low"
    }
  ],

  "architecture_decisions": [
    {
      "id": "decision-1",
      "question": "What we decided",
      "decision": "What we chose",
      "rationale": "Why"
    }
  ],

  "no_gos": ["Things explicitly not in scope"],
  "rabbit_holes": ["Tricky areas that could blow appetite"],
  "open_questions": ["Questions that emerged during shaping"],

  "has_hero_screens": false,
  "mockup_status": "not-started|in-progress|approved",
  "needs_spike": false
}
```

---

## Breadboard Requirements

Breadboards are fat-marker sketches in HTML:
- Use semantic HTML (no CSS frameworks)
- Show layout and information hierarchy, not visual design
- Include all interactive elements (buttons, forms, navigation)
- Annotate with data flow notes
- Save to: `cycles/[current]/design/[scope-id]/breadboard.html`

---

## Triggers

Load this skill when:
- User invokes `/shape`
- Prometheus detects planning/product conversation
- Any scope shaping activity
