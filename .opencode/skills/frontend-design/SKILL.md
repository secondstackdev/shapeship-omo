# Frontend Design

## What This Skill Teaches

How to implement UI that respects the project's design system (`brand.md`) rather than using generic defaults. This skill supplements (not replaces) OhMyOpenCode's built-in `frontend-ui-ux` skill.

Without it: UI implementation uses generic choices (Inter/Roboto, default colour palettes, predictable layouts) even when a project-specific design system exists.

---

## Mandatory First Step

**Before writing any UI code:**

1. Read `brand.md` from project root
2. If `brand.md` does not exist, pause and prompt user to run `/shape --brand`
3. Extract all design tokens: colours, typography, spacing, motion, breakpoints

---

## Design Token Compliance

Every UI element must use tokens from `brand.md`:

| Token Type | Rule |
|------------|------|
| **Colours** | Use only colours defined in brand.md. No generic hex codes. |
| **Typography** | Use only font families, sizes, and weights from brand.md. |
| **Spacing** | Use the spacing scale from brand.md (e.g., 4px, 8px, 16px, 24px, 32px). |
| **Motion** | Use animation durations and easings from brand.md. |
| **Breakpoints** | Use responsive breakpoints defined in brand.md. |

---

## Mockup Compliance

For scopes with `has_hero_screens: true`:

1. Check for approved mockup at `cycles/[current]/design/[scope-id]/mockup-approved.html`
2. Implement against the approved mockup — deviations must be flagged
3. If no approved mockup exists, generate 2-3 variants first (see Shape Up skill)

---

## State Requirements

Every hero screen must handle three states:

1. **Empty state** — What shows when there's no data?
2. **Error state** — What shows when something fails?
3. **Loading state** — What shows while waiting?

These are not afterthoughts. Design them with the same care as the happy path.

---

## Component Patterns

When building components:

- **Atomic design:** Build atoms → molecules → organisms → templates
- **Composition over inheritance:** Favour composing small components over large configurable ones
- **Props as API:** Every prop should have a clear purpose. Avoid "kitchen sink" components.
- **Accessibility first:** Keyboard navigation, focus states, screen reader labels, colour contrast

---

## Supplementary Skills

Load alongside this skill:
- `frontend-ui-ux` — OhMyOpenCode's built-in UI/UX skill for general aesthetics
- `shape-up-methodology` — For mockup generation and breadboard requirements

---

## Triggers

Load this skill for any scope with:
- `scope_type: "frontend"` or `"full-stack"`
- `has_hero_screens: true`
