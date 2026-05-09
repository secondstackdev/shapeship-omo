#!/bin/bash
# Test runner for Shape Ship harness
# Usage: ./tests/test-workflow.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
TESTS_PASSED=0
TESTS_FAILED=0

echo "=========================================="
echo "Shape Ship Harness — End-to-End Test"
echo "=========================================="
echo ""

# Helper functions
pass() {
  echo "  ✅ $1"
  TESTS_PASSED=$((TESTS_PASSED + 1))
}

fail() {
  echo "  ❌ $1"
  TESTS_FAILED=$((TESTS_FAILED + 1))
}

section() {
  echo ""
  echo "📦 $1"
  echo "------------------------------------------"
}

# ============================================
# TEST 1: File Structure
# ============================================
section "Phase 1: Foundation Files"

if [ -f "$PROJECT_DIR/AGENTS.md" ]; then
  pass "AGENTS.md exists"
else
  fail "AGENTS.md missing"
fi

if [ -f "$PROJECT_DIR/product.md" ]; then
  pass "product.md exists"
else
  fail "product.md missing"
fi

if [ -f "$PROJECT_DIR/architecture.md" ]; then
  pass "architecture.md exists"
else
  fail "architecture.md missing"
fi

if [ -f "$PROJECT_DIR/verify.sh" ]; then
  pass "verify.sh exists"
else
  fail "verify.sh missing"
fi

if [ -x "$PROJECT_DIR/verify.sh" ]; then
  pass "verify.sh is executable"
else
  fail "verify.sh not executable"
fi

# ============================================
# TEST 2: Skills
# ============================================
section "Phase 2: Skills"

for skill in shape-up qa-criteria session-protocols frontend-design work-orchestration qa-orchestration retro-orchestration; do
  if [ -f "$PROJECT_DIR/.opencode/skills/$skill/SKILL.md" ]; then
    pass "Skill '$skill' exists"
  else
    fail "Skill '$skill' missing"
  fi
done

# ============================================
# TEST 3: Scripts
# ============================================
section "Phase 3: Helper Scripts"

for script in update-scope.sh create-progress-note.sh init-cycle.sh mirror-learnings.sh; do
  if [ -f "$PROJECT_DIR/scripts/$script" ]; then
    pass "Script '$script' exists"
  else
    fail "Script '$script' missing"
  fi
  
  if [ -x "$PROJECT_DIR/scripts/$script" ]; then
    pass "Script '$script' is executable"
  else
    fail "Script '$script' not executable"
  fi
done

# ============================================
# TEST 4: Templates
# ============================================
section "Phase 4: Templates"

for template in scope.json pitch.md cycle.json retro.md; do
  if [ -f "$PROJECT_DIR/cycles/_template/$template" ]; then
    pass "Template '$template' exists"
  else
    fail "Template '$template' missing"
  fi
done

for learning in conventions.md gotchas.md decisions.md; do
  if [ -f "$PROJECT_DIR/cycles/_template/learnings/$learning" ]; then
    pass "Learning template '$learning' exists"
  else
    fail "Learning template '$learning' missing"
  fi
done

# ============================================
# TEST 5: Cycle 1 Test Data
# ============================================
section "Phase 5: Test Cycle (Pulse)"

if [ -d "$PROJECT_DIR/cycles/cycle-1" ]; then
  pass "Test cycle exists"
else
  fail "Test cycle missing"
fi

if [ -f "$PROJECT_DIR/cycles/cycle-1/cycle.json" ]; then
  pass "cycle.json exists"
else
  fail "cycle.json missing"
fi

if [ -f "$PROJECT_DIR/cycles/cycle-1/pitch.md" ]; then
  pass "pitch.md exists"
else
  fail "pitch.md missing"
fi

if [ -f "$PROJECT_DIR/cycles/cycle-1/mvp-brief.md" ]; then
  pass "mvp-brief.md exists"
else
  fail "mvp-brief.md missing"
fi

EXPECTED_SCOPES=4
ACTUAL_SCOPES=$(find "$PROJECT_DIR/cycles/cycle-1/scopes" -name "*.json" | wc -l)
if [ "$ACTUAL_SCOPES" -eq "$EXPECTED_SCOPES" ]; then
  pass "All $EXPECTED_SCOPES scope JSONs exist"
else
  fail "Expected $EXPECTED_SCOPES scopes, found $ACTUAL_SCOPES"
fi

# ============================================
# TEST 6: verify.sh Validation
# ============================================
section "Phase 6: verify.sh"

cd "$PROJECT_DIR"
if ./verify.sh > /tmp/verify-output.txt 2>&1; then
  pass "verify.sh passes"
else
  fail "verify.sh failed"
  cat /tmp/verify-output.txt | sed 's/^/    /'
fi

# ============================================
# TEST 7: Script Functionality
# ============================================
section "Phase 7: Script Tests"

# Test update-scope.sh
cd "$PROJECT_DIR"
if ./scripts/update-scope.sh pulse-auth hill_position 0.5 > /dev/null 2>&1; then
  pass "update-scope.sh runs successfully"
  
  # Verify the update worked
  if python3 -c "import json; d=json.load(open('cycles/cycle-1/scopes/pulse-auth.json')); exit(0 if d['hill_position']==0.5 else 1)" 2>/dev/null; then
    pass "update-scope.sh correctly updates field"
  else
    fail "update-scope.sh did not update field correctly"
  fi
  
  # Reset for clean state
  ./scripts/update-scope.sh pulse-auth hill_position 0.0 > /dev/null 2>&1
else
  fail "update-scope.sh failed to run"
fi

# Test create-progress-note.sh
if ./scripts/create-progress-note.sh pulse-auth "test-progress" > /dev/null 2>&1; then
  pass "create-progress-note.sh runs successfully"
  
  NOTE_FILE=$(find "$PROJECT_DIR/cycles/cycle-1/progress" -name "*pulse-auth*test-progress*" | head -1)
  if [ -n "$NOTE_FILE" ]; then
    pass "Progress note created with correct naming"
    rm "$NOTE_FILE"
  else
    fail "Progress note not found with expected naming"
  fi
else
  fail "create-progress-note.sh failed to run"
fi

# ============================================
# TEST 8: Scope JSON Schema Validation
# ============================================
section "Phase 8: Scope JSON Schema"

for scope_file in "$PROJECT_DIR"/cycles/cycle-1/scopes/*.json; do
  SCOPE_NAME=$(basename "$scope_file" .json)
  
  # Check required fields
  if python3 -c "
import json, sys
with open('$scope_file') as f:
    d = json.load(f)
required = ['id', 'title', 'description', 'scope_type', 'status', 'hill_position', 'appetite_weeks', 'project_context', 'tasks', 'unknowns', 'test_scenarios', 'architecture_decisions', 'no_gos', 'rabbit_holes', 'open_questions']
missing = [f for f in required if f not in d]
if missing:
    print(f'Missing: {missing}')
    sys.exit(1)
# Check project_context fields
pc = d.get('project_context', {})
pc_required = ['is_new_project', 'is_mvp_scope', 'cycle_number']
pc_missing = [f for f in pc_required if f not in pc]
if pc_missing:
    print(f'project_context missing: {pc_missing}')
    sys.exit(1)
" 2>/dev/null; then
    pass "Scope '$SCOPE_NAME' has valid schema"
  else
    fail "Scope '$SCOPE_NAME' schema invalid"
  fi
done

# ============================================
# TEST 9: Pitch Structure
# ============================================
section "Phase 9: Pitch Validation"

PITCH_FILE="$PROJECT_DIR/cycles/cycle-1/pitch.md"
REQUIRED_SECTIONS=("Problem" "Appetite" "Solution" "MVP Rationale" "Cycle 2 Seeds" "Rabbit Holes" "No-Gos" "Test Scenarios" "Architecture Decisions" "Scopes")

for section_name in "${REQUIRED_SECTIONS[@]}"; do
  if grep -q "## $section_name" "$PITCH_FILE" 2>/dev/null; then
    pass "Pitch has '$section_name' section"
  else
    fail "Pitch missing '$section_name' section"
  fi
done

# ============================================
# TEST 10: Product Vision
# ============================================
section "Phase 10: Product Vision"

PRODUCT_FILE="$PROJECT_DIR/product.md"
REQUIRED_PRODUCT_SECTIONS=("One Sentence" "Who It's For" "Full Potential" "Core Differentiator" "Competitive Landscape" "Riskiest Assumptions")

for section_name in "${REQUIRED_PRODUCT_SECTIONS[@]}"; do
  if grep -q "## $section_name" "$PRODUCT_FILE" 2>/dev/null; then
    pass "product.md has '$section_name' section"
  else
    fail "product.md missing '$section_name' section"
  fi
done

# ============================================
# SUMMARY
# ============================================
echo ""
echo "=========================================="
echo "Test Summary"
echo "=========================================="
echo "  Passed: $TESTS_PASSED"
echo "  Failed: $TESTS_FAILED"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
  echo "🎉 All tests passed! Harness is ready."
  exit 0
else
  echo "⚠️  Some tests failed. Review output above."
  exit 1
fi
