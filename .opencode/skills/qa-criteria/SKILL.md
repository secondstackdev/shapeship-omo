# QA Criteria

## What This Skill Teaches

How to evaluate build quality against pitch-level requirements, not just generic code quality. This skill ensures QA finds the specific issues that matter for this scope — pitch scenario failures, no-go violations, brand compliance — rather than generic linting.

Without it: QA finds style issues while missing that a critical pitch scenario doesn't work.

---

## QA Pipeline

1. **Automated checks:** Run `./verify.sh`, check test suite
2. **Scenario coverage:** Verify every pitch scenario works
3. **No-go compliance:** Confirm no-gos were honoured
4. **Design compliance:** Compare against `brand.md` and approved mockups
5. **Security assessment:** Check for common vulnerabilities

---

## Severity Triage

| Emoji | Severity | Definition | Examples |
|-------|----------|------------|----------|
| 🔴 | **BLOCKING** | Ship-stopping | Pitch scenario fails, security vuln, verify.sh fails, crash |
| 🟡 | **SHOULD FIX** | Important but not ship-blocking | Edge case bug, accessibility issue, missing test, perf regression |
| 🟢 | **MINOR** | Polish | Layout nit, copy inconsistency, non-critical |

**Rule:** A scope with any 🔴 cannot ship. Fix and re-verify.

---

## Test Scenario Verification

For each `test_scenarios[]` in the scope JSON:

1. **Can I reproduce the scenario?** Walk through the exact situation described.
2. **Does the outcome match?** The "then [outcome]" must happen.
3. **Are error paths covered?** What happens when the scenario goes wrong?

Document results in the QA findings file.

---

## No-Go Compliance Check

For each item in `no_gos[]`:
- Confirm it was NOT built
- Check for scope creep (things that look like the no-go but aren't exactly)
- Flag any "accidental" implementation of no-go items

---

## Design Compliance

For scopes with `has_hero_screens: true`:

1. Read `brand.md` — verify all UI uses brand tokens (colours, typography, spacing, motion)
2. Read approved mockup at `cycles/[current]/design/[scope-id]/mockup-approved.html`
3. Compare implemented screens against mockup — deviations must be flagged
4. Check empty states, error states, loading states (not just happy path)

---

## Coverage Heuristic

A scope is adequately tested when:
- [ ] All pitch scenarios have automated or manual test coverage
- [ ] Happy path has end-to-end coverage
- [ ] Primary error states are tested
- [ ] Security-sensitive paths have extra coverage

---

## QA Findings Document

Output template: `cycles/[current]/scopes/qa-[scope-id].md`

```markdown
# QA: [scope-id]
**Date:** [date]
**Verdict:** SHIP / BLOCK

## Findings
| Severity | Area | Description | Test Scenario |
|---|---|---|---|

## Test Scenario Coverage
| Scenario ID | Description | Result |
|---|---|---|

## No-Go Compliance
[Confirm each no-go was honoured]

## Design Compliance
[If applicable — brand.md and mockup comparison]

## Recommendations
[Optional improvements not required for ship]
```

---

## Triggers

Load this skill when:
- User invokes `/qa`
- `review-work` skill is active for a scoped build
- Any quality assessment activity
