# AGENTS.md — Shape Ship for OhMyOpenCode

## Project

- **Name:** [project name]
- **Stack:** [e.g., React Native / Expo / TypeScript / Supabase]
- **Repo:** [GitHub URL]

## Non-Functional Requirements

- [e.g., Offline-first: core features must work without network]
- [e.g., Performance: initial load < 3s on 3G]
- [e.g., Accessibility: WCAG 2.1 AA minimum]
- [e.g., i18n: Traditional Chinese + English from day one]

## Design System

- **Brand & design tokens:** See `brand.md` (created via `/shape --brand`, updated during cooldown only).
- **Frontend design skill:** `.opencode/skills/frontend-design/` — always use `brand.md` tokens, never generic defaults.
- **Mockups:** `cycles/[current]/design/[scope-id]/` — generated during `/work` for hero screens.

## Architectural Constraints

- [e.g., All state management through Zustand — no Redux, no MobX]
- [e.g., API calls go through a single service layer — components never call APIs directly]
- [e.g., No ORM — use raw SQL via Supabase client]

## Work Routing

When given a task, determine the route first:

- **Scope work** (scope JSON exists): Run `/work` — explore → oracle → implement pipeline.
- **Bug fix** (`bug` label, root cause clear): Fix directly. Write failing test, fix it, run `./verify.sh`, open PR.
- **Complex bug** (root cause unclear): Investigate before fixing. If structural, comment on issue with `needs-shaping` label instead of patching.
- **Spike** (`needs_spike: true` in scope): Timeboxed investigation only. Produce validation proof or report. No production code.

## Git Protocol

**Branches:** `main` (protected), `feat/[scope-id]`, `fix/[issue-number]`, `spike/[scope-id]`

**Commits:** `[scope-id] short description` — include scope ID in every message so git log is filterable.
For auth, payments, migrations, or security-sensitive changes: smaller commits, extra test coverage, prefix `[SENSITIVE]`.

**Pull requests:** One PR per scope. Description must reference scope file. Never force push to shared branches. Never commit to main directly. Never merge your own PR without QA review.

**Parallel agents:** Multiple agents MUST be on separate branches for separate scopes. Merge conflicts resolved by rebasing, never force-pushing.

## Context Management

IMPORTANT: When context exceeds 60%, recommend starting a fresh session before proceeding.

When compacting, always preserve:
- Current scope ID and task being worked on
- All files modified this session
- verify.sh status and last output
- Any learnings not yet written to learnings files

## OhMyOpenCode Category Mapping

| Shape Ship Role | OhMyOpenCode Category | Used For |
|-----------------|----------------------|----------|
| researcher | `explore` | Read-only codebase exploration |
| reviewer | `oracle` | Architecture review, GO/NO-GO decisions |
| implementer | `deep` or `visual-engineering` | End-to-end implementation |
| verifier | `review-work` skill | 5-agent parallel review |

Load relevant skills before delegation:
- `/shape` → load `shape-up-methodology` skill
- `/work` with UI → load `frontend-design` skill
- `/qa` → load `qa-criteria` skill
- Session management → load `session-protocols` skill

## Verification

Run `./verify.sh` after every implementation task. Fix all failures before declaring complete.

The verification loop is:
1. `lsp_diagnostics` on all changed files
2. Run relevant tests
3. Run `./verify.sh`
4. For user-visible changes: actually run and verify behavior
