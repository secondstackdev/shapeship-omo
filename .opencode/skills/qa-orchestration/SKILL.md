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

### Step 2: Qualitative Review

#### 2.1 Test Scenario Coverage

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

#### 2.3 Design Compliance (UI Scopes Only)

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

#### 2.5 Code Quality

Check for:
- Type safety (no `as any`, no `@ts-ignore`)
- Error handling (no empty catch blocks)
- Test coverage (not just happy path)
- Dead code removal
- Consistent patterns with rest of codebase

Issues here = 🟡 or 🟢 depending on severity.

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
