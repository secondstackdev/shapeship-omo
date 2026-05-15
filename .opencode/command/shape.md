# /shape — Shape Up Pitch Command

> Loads the `shape-up` skill and guides the shaping process.

## Modes

Determine mode from the flag or context:

### `--new-project` (Phase 0 → 1 → 2)

Use when there is no `product.md` yet, or when starting a brand-new product.

**Phase 0 — Product Vision** (no appetite constraint, no scope)
1. Interview the user about the product vision, users, and strategy
2. Produce `product.md` with: one-sentence description, user types, full potential, riskiest assumptions
3. 🛑 CHECKPOINT: User confirms product.md before proceeding
4. Prompt: "Run `/shape --brand` next to create the design system before shaping features."

**Phase 1 — MVP Identification**
1. Compress the full vision into its minimum viable expression
2. Identify the one thing that proves core value
3. Define explicit exclusions — what we're NOT building in v1
4. Identify the single riskiest assumption the MVP must validate
5. 🛑 CHECKPOINT: User confirms MVP brief before proceeding

**Phase 2 — First Pitch** (standard shaping process)
- Struggling moment drawn from MVP brief
- Appetite applied to MVP brief (6 weeks max)
- Standard Phase B and C from below
- Add **MVP Rationale** and **Cycle 2 Seeds** sections to pitch.md
- `product.md` is NOT updated during this phase

### `--brand` (Design System Only)

1. Read `product.md`
2. Generate `brand.md` with: typography, colours, spacing scale, motion principles, interactive states, breakpoints, accessibility requirements
3. Include anti-patterns: what NOT to use (generic fonts, default palettes, common AI aesthetic)
4. 🛑 CHECKPOINT: User approves brand.md

### Standard (no flag) — Next Feature Pitch

**Precondition:** `product.md` must exist. If not, suggest `/shape --new-project`.

**Phase A — Problem, Appetite, Viability**

1. Read `product.md` and `architecture.md` for context
2. Articulate the struggling moment: "A [user type] is [situation], but [pain point], so they [current workaround]."
3. Set appetite: small batch (1–2 weeks) or big batch (6 weeks). Not negotiable — if it doesn't fit, reshape or split.
4. Viability challenge: does this align with product strategy? Is now the right time? Does it serve the primary user?
5. 🛑 CHECKPOINT 1: User confirms problem + appetite

**Phase B — Solution, Breadboards, Architecture, Test Scenarios**

1. Sketch the solution at fat-marker breadth (not wireframes, not specs — abstraction level that leaves room for implementation judgment)
2. Generate HTML breadboard files: `cycles/[current]/design/[scope-id]/breadboard.html`
3. Identify architectural decisions needed (data model, API shape, state management)
4. Write test scenarios: "When [situation], then [outcome]" — these become QA criteria later
5. Identify rabbit holes (tricky areas that could blow the appetite)
6. Declare no-gos (things explicitly NOT being built)
7. 🛑 CHECKPOINT 2: User confirms solution + breadboards

**Checkpoint 2.5 — Adversarial Design Challenge**

Challenge the design before scope decomposition:

1. **Simplicity test:** Can we solve this with half the UI?
2. **Integration stress test:** Are we underestimating integration complexity?
3. **Scope honesty test:** Is this optimism-biased or honestly scoped?
4. **Future-PM test:** Will a future PM wish we'd done this differently?
5. **Architecture test:** Does this decision close doors we might need open?

🛑 CHECKPOINT 2.5: Must address any failing stress test before proceeding.

**Phase C — Pitch & Scope Decomposition**

1. Write `cycles/[current]/pitch.md` following the pitch template
2. Decompose into scopes — vertical slices, independent deployable, fits appetite
3. Create one `cycles/[current]/scopes/[scope-id].json` per scope (use scope JSON schema)
4. Each scope must have: tasks, unknowns, test_scenarios, architecture_decisions, no_gos, rabbit_holes, hill_position (starts at 0.0)
5. 🛑 CHECKPOINT 3: User confirms pitch + scope decomposition

## Output Artifacts

- `product.md` (new-project mode only)
- `brand.md` (brand mode only)
- `cycles/[current]/pitch.md`
- `cycles/[current]/scopes/[scope-id].json` (one per scope)
- `cycles/[current]/design/[scope-id]/breadboard.html` (for each user-facing flow)

## After /shape

Tell the user:
"Pitch complete. Next steps:
- Run `/work scope-id` to start building a scope
- Review scope JSONs — adjust tasks, unknowns, and test scenarios before starting"