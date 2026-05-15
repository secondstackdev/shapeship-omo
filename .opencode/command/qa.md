# /qa — Independent Quality Review

> Loads the `qa-orchestration` and `qa-criteria` skills. Must run in a **fresh session** — never the same session as `/work`.

## ⚠️ CRITICAL: Fresh Session Required

This command MUST run in a fresh session with NO build context. The reviewer must NOT:
- Read progress notes from the build session
- Read git commit messages for context
- Have any memory of implementation decisions

The reviewer reads ONLY: scope JSON, pitch.md, brand.md, approved mockups, and the source code itself.

## Pre-Flight Checklist

1. [ ] Confirm this is a **fresh session** (not same session as `/work`)
2. [ ] Read `AGENTS.md` — stack, constraints
3. [ ] Read `product.md` — vision context
4. [ ] Read scope JSON at `cycles/[current]/scopes/[scope-id].json`
5. [ ] Read `cycles/[current]/pitch.md` — test scenarios, no-gos, rabbit holes
6. [ ] Read `cycles/[current]/scopes/qa-[scope-id].md` if exists (previous QA)
7. [ ] Read all progress notes for this scope
8. [ ] Read `brand.md` if scope has UI work
9. [ ] Check for approved mockup at `cycles/[current]/design/[scope-id]/mockup-approved.html`

Load both `qa-orchestration` and `qa-criteria` skills, then follow the 3-stream review pipeline below.

## QA Pipeline — Three Review Streams

Stream 1 and Stream 2 run first (can run in parallel), then Stream 3 runs after both complete.

---

### Stream 1: Requirements & Edge Cases

**Objective:** Verify the implementation does what the pitch said it would, and find edge cases the build missed.

**Route:** Use `deep` category for functional testing, `explore` category for codebase-wide edge case hunting.

**Checks:**
1. **Test scenario coverage** — Walk every `test_scenarios[]` from scope JSON. For each:
   - Execute it (or trace through code)
   - Mark status: TESTED or FAILING
   - If a scenario isn't tested, the feature isn't done
2. **Edge cases** — What happens with: empty input? null values? unicode? concurrent requests? very long strings? negative numbers? missing optional fields?
3. **No-go compliance** — Verify nothing from `no_gos[]` was built. Each no-go is an explicit contract. If something was built that was declared a no-go, that's a 🔴 BLOCKING finding.
4. **Scope boundary** — Is there scope creep? Did the implementation go beyond what the scope JSON defined?

**Severity:**
- 🔴 BLOCKING: Pitch scenario fails, scope creep detected, no-go violated
- 🟡 SHOULD FIX: Edge case bug, missing test for pitch scenario
- 🟢 MINOR: Cosmetic edge case, unlikely input

---

### Stream 2: Security

**Objective:** Find vulnerabilities before they reach users.

**Route:** Use `oracle` category for security review. The oracle reads all changed files with security mindset.

**Checks (OWASP Top 10 quick scan):**
1. **A01 — Broken Access Control:** Auth bypass, privilege escalation, missing auth checks
2. **A02 — Cryptographic Failures:** Sensitive data exposed, weak hashing, hardcoded secrets
3. **A03 — Injection:** SQL injection, XSS, command injection, template injection
4. **A04 — Insecure Design:** Missing rate limiting, no CSRF protection, predictable IDs
5. **A05 — Security Misconfiguration:** Default credentials, unnecessary services enabled, verbose errors in production
6. **A07 — Identification Failures:** Weak passwords, missing MFA, session fixation
7. **Input validation:** Every user input validated on server side?
8. **Auth/Authz:** Every endpoint checks authorization, not just authentication?
9. **Data exposure:** Any PII logged? Any API returning more data than needed?
10. **Dependencies:** `npm audit` or equivalent — any known CVEs?

**Severity:**
- 🔴 BLOCKING: Auth bypass, injection, data exposure, secrets in code
- 🟡 SHOULD FIX: Missing rate limiting, verbose errors, weak validation
- 🟢 MINOR: Dependency audit advisory (low severity)

---

### Stream 3: Architecture & Clean Code

**Objective:** Verify the implementation matches the approved plan and follows good architectural patterns.

**Route:** Use `oracle` category for architecture review. This is a SEPARATE review from the pre-code oracle review in `/work` Step 3. That reviewed the PLAN. This reviews the IMPLEMENTATION against the plan.

**Important:** Do NOT reuse the pre-code review context. Approach the code fresh: "Does this implementation actually follow the architecture we approved?"

**Checks:**
1. **Plan vs. implementation match** — Compare the approved plan against the actual code. Flag every deviation. Some deviations are justified (unknowns resolved differently), but they must be explained.
2. **Module boundaries** — Are module boundaries respected? No layer violations (UI importing data layer directly, business logic in controllers)?
3. **Type safety** — Any `any` types leaking in? Missing null checks? Inconsistent optional handling?
4. **Error handling** — Are errors caught, logged, and surfaced consistently? No swallowed errors. No bare `try/catch` blocks that hide failures.
5. **Dead code** — Unused imports, unreachable branches, commented-out code, unused exports?
6. **Pattern consistency** — Do all API calls follow the same pattern? State management consistent? Component structure follows conventions?
7. **Architectural decisions from `architecture.md`** — Were they followed? Any undocumented deviations?
8. **Extensibility** — Can the next scope add features without refactoring? Or did this scope paint us into a corner?

**Severity:**
- 🔴 BLOCKING: Layer violation missing auth boundary, architectural decision violated
- 🟡 SHOULD FIX: Inconsistent error handling, dead code, type safety issues
- 🟢 MINOR: Style inconsistency, minor pattern deviation

---

## Triage & Verdict

After all three streams complete, consolidate findings:

| Severity | Label | Action |
|----------|-------|--------|
| 🔴 | BLOCKING | Must fix before ship. Scope returns to `/work`. |
| 🟡 | SHOULD FIX | Fix this cycle if possible. Not a ship blocker. |
| 🟢 | MINOR | Track for later. Don't block shipping. |

**Rule:** Any 🔴 BLOCKING finding = overall verdict is **BLOCK**. The scope cannot ship.

## Output

Write findings to `cycles/[current]/scopes/qa-[scope-id].md` using this template:

```markdown
# QA: [scope-id]
**Date:** [YYYY-MM-DD]
**Reviewer:** [fresh session identifier]
**Verdict:** SHIP / BLOCK

## Stream 1: Requirements & Edge Cases
| Severity | Finding | Test Scenario | Details |
|----------|---------|--------------|---------|

## Stream 2: Security
| Severity | Category | Finding | OWASP Ref | Details |
|----------|----------|---------|-----------|---------|

## Stream 3: Architecture & Clean Code
| Severity | Category | Finding | Architecture Principle | Details |
|----------|----------|---------|----------------------|---------|

## Test Scenario Coverage
| Scenario ID | Description | Result |
|-------------|-------------|--------|

## No-Go Compliance
[Verify each no-go was honoured]

## Design Compliance (if applicable)
[Compare against brand.md and approved mockups]

## Summary
- 🔴 BLOCKING: [count]
- 🟡 SHOULD FIX: [count]
- 🟢 MINOR: [count]
- **Verdict:** SHIP / BLOCK
```

If verdict is BLOCK: update scope JSON `status` to `"ready-for-qa"` (stays), list all 🔴 findings at top. Scope returns to `/work` for fixes then re-QA.

If verdict is SHIP: update scope JSON `status` to `"qa-done"`.