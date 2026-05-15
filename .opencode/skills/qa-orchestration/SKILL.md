# QA Orchestration

## What This Skill Teaches

How to execute the `/qa` command: independent quality review of a completed scope against pitch requirements, with structured findings and severity triage.

Without it: QA finds generic issues rather than pitch-specific problems. Scope creep goes undetected. Test scenarios are assumed covered but never verified.

---

## Pre-Flight Checklist

Before starting `/qa`:

1. [ ] Confirm this is a **fresh session** (not same session as `/work`)
2. [ ] Read `AGENTS.md` — stack, constraints
3. [ ] Read `product.md` — vision context
4. [ ] Read scope JSON at `cycles/[current]/scopes/[scope-id].json`
5. [ ] Read `cycles/[current]/pitch.md` — test scenarios, no-gos, rabbit holes
6. [ ] Read `cycles/[current]/scopes/qa-[scope-id].md` if exists (previous QA)
7. [ ] Read all progress notes for this scope
8. [ ] Check for approved mockup at `cycles/[current]/design/[scope-id]/mockup-approved.html`
9. [ ] Read `brand.md` if scope has UI work

---

## QA Pipeline

### Step 1: Automated Verification

**Run:** `./verify.sh`
- Must pass. Any failure = 🔴 BLOCKING.

**Run:** `lsp_diagnostics` on all changed files
- Zero errors required.

**Run:** Test suite
- All tests must pass.

**If any automated check fails:**
- Document as 🔴 BLOCKING
- Do not proceed to qualitative review until fixed
- Scope returns to `/work`

---

### Step 2: Three-Stream Review

Run three independent review streams. Streams 1 and 2 can run in parallel. Stream 3 runs after both complete.

---

#### Stream 1: Requirements & Edge Cases

**Route:** `deep` category for functional testing, `explore` category for codebase-wide edge case hunting.

##### 2.1 Test Scenario Coverage

For each `test_scenarios[]` in scope JSON:

1. **Can I reproduce the scenario?**
   - Walk through exact situation described
   - Use actual UI or API, not just code review

2. **Does the outcome match?**
   - The "then [outcome]" must happen
   - Document result: PASS / FAIL / PARTIAL

3. **Are error paths covered?**
   - What happens when scenario goes wrong?
   - Is failure handled gracefully?

**Template:**
```
| Scenario ID | Description | Result | Notes |
|---|---|---|---|
```

#### 2.2 No-Go Compliance

For each `no_gos[]`:

- [ ] Confirm it was NOT built
- [ ] Check for scope creep (things that look like the no-go)
- [ ] Flag any accidental implementation

**If any no-go was violated:** 🔴 BLOCKING

#### 2.3 Edge Case Hunting

Actively seek edge cases the build missed:
- Empty input, null values, very long strings, unicode, negative numbers
- Concurrent requests, race conditions, timeout scenarios
- Missing optional fields, wrong types, boundary values
- What happens when external dependencies fail (API down, DB timeout)?

Document each edge case with: input, expected behavior, actual behavior.

---

#### Stream 2: Security

**Route:** `oracle` category with security mindset. Reads all changed files looking for vulnerabilities.

##### 2.4 Security Assessment (OWASP Top 10 Quick Scan)

Check for:
- **A01 — Broken Access Control:** Auth bypass, privilege escalation, missing auth checks
- **A02 — Cryptographic Failures:** Sensitive data exposed, weak hashing, hardcoded secrets
- **A03 — Injection:** SQL injection, XSS, command injection, template injection
- **A04 — Insecure Design:** Missing rate limiting, no CSRF protection, predictable IDs
- **A05 — Security Misconfiguration:** Default credentials, verbose errors in production
- **A07 — Identification Failures:** Weak passwords, missing MFA, session fixation
- Input validation: Every user input validated on server side?
- Auth/Authz: Every endpoint checks authorization, not just authentication?
- Data exposure: Any PII logged? Any API returning more data than needed?
- Dependencies: Run `npm audit` or equivalent — any known CVEs?

Any security issue = 🔴 BLOCKING

---

#### Stream 3: Architecture & Clean Code

**Route:** `oracle` category, reviewing IMPLEMENTATION against the APPROVED PLAN. This is separate from the pre-code oracle review in `/work` Step 3.

> **Important:** This stream checks the code that was actually written, not the plan that was approved. Don't reuse pre-code review context. Approach the code fresh: "Does this implementation actually follow the architecture we approved?"

##### 2.5 Plan vs. Implementation Match

Compare the approved implementation plan against the actual code:
- Were all planned files created/modified?
- Were any unplanned files changed?
- For each deviation: is it justified by unknowns resolved during build, or is it scope creep?

##### 2.6 Architectural Adherence

- Are module boundaries respected? No layer violations (UI importing data layer, business logic in controllers)?
- Were architectural decisions from `architecture.md` followed?
- Is the code extensible? Can the next scope add features without refactoring?

##### 2.7 Code Quality

- Type safety: No `any` types, no `@ts-ignore`, no `as unknown as`
- Error handling: No empty catch blocks, errors are logged and surfaced consistently
- Dead code: No unused imports, unreachable branches, commented-out code
- Pattern consistency: API calls follow same pattern, state management consistent, component structure follows conventions
- Test quality: Tests assert meaningful behavior, not just "doesn't throw"

| Severity | Example |
|----------|---------|
| 🔴 BLOCKING | Layer violation, architectural decision violated, auth boundary missing |
| 🟡 SHOULD FIX | Inconsistent error handling, `any` type leak, dead code, poor test assertion |
| 🟢 MINOR | Style inconsistency, minor pattern deviation |

---

#### 2.8 Design Compliance (UI Scopes Only)

For scopes with `has_hero_screens: true`:

1. Read `brand.md`
2. Read approved mockup
3. Compare implemented screens:
   - Colours match brand tokens?
   - Typography matches?
   - Spacing matches?
   - Layout matches mockup?
4. Check three states:
   - Empty state implemented?
   - Error state implemented?
   - Loading state implemented?

**Deviations must be flagged.** Minor deviations = 🟡. Major = 🔴.

#### 2.4 Security Assessment

Check for:
- Auth bypass opportunities
- Injection vulnerabilities (SQL, XSS, command)
- Sensitive data exposure (tokens, PII)
- Rate limiting absence
- CORS misconfiguration

Any security issue = 🔴 BLOCKING

---

### Step 3: Severity Triage

Classify all findings:

| Emoji | Severity | Action |
|-------|----------|--------|
| 🔴 | BLOCKING | Must fix before ship. Scope returns to `/work`. |
| 🟡 | SHOULD FIX | Fix before ship if time permits. Can ship with known issue. |
| 🟢 | MINOR | Polish. Can be deferred to next cycle. |

**Rule:** Any 🔴 = overall verdict is BLOCK. No exceptions.

---

### Step 4: Write QA Findings

**File:** `cycles/[current]/scopes/qa-[scope-id].md`

```markdown
# QA: [scope-id]
**Date:** [YYYY-MM-DD]
**Reviewer:** [who ran QA]
**Verdict:** SHIP / BLOCK

## Findings
| Severity | Area | Description | Test Scenario |
|---|---|---|---|

## Test Scenario Coverage
| Scenario ID | Description | Result | Notes |
|---|---|---|---|

## No-Go Compliance
- [ ] No-go 1: [description] — [COMPLIANT / VIOLATED]
- [ ] No-go 2: [description] — [COMPLIANT / VIOLATED]

## Design Compliance
[If applicable — brand.md and mockup comparison]
- Screens match mockup: [YES / NO — details]
- Empty state: [IMPLEMENTED / MISSING]
- Error state: [IMPLEMENTED / MISSING]
- Loading state: [IMPLEMENTED / MISSING]

## Security Assessment
- Auth: [PASS / CONCERN — details]
- Injection: [PASS / CONCERN — details]
- Data exposure: [PASS / CONCERN — details]

## Recommendations
[Optional improvements not required for ship]

## Confidence
- **Functionality:** [HIGH / MEDIUM / LOW]
- **Design:** [HIGH / MEDIUM / LOW]
- **Security:** [HIGH / MEDIUM / LOW]
- **Test coverage:** [HIGH / MEDIUM / LOW]
```

---

### Step 5: Update Scope JSON

If verdict is SHIP:
- `status: "qa-done"`
- Add `qa_date` field

If verdict is BLOCK:
- `status: "in-progress"` (returns to work)
- Add `qa_blockers` array with finding IDs

---

## Important Principles

- **QA is independent.** Never QA your own work. Fresh session, fresh eyes.
- **Test scenarios are the spec.** If a scenario isn't tested, the feature isn't done.
- **No-gos are hard boundaries.** Violating a no-go is automatic BLOCK.
- **Be honest about confidence.** Low confidence in any area = flag it.

---

## Triggers

Load this skill when:
- User invokes `/qa [scope-id]`
- Scope status is "ready-for-qa"
- review-work skill is active
