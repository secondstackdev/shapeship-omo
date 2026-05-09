#!/bin/bash
# verify.sh — Deterministic verification script
# Edit this file to add your project's verification steps.
# This script is run automatically after implementation tasks.

set -euo pipefail

ERRORS=0

echo "🔍 Running verification checks..."

# ============================================
# STEP 1: Scope JSON validation
# ============================================
echo "📋 Checking scope JSON files..."

if [ -d "cycles" ]; then
  for scope_file in cycles/*/scopes/*.json; do
    if [ -f "$scope_file" ]; then
      # Validate required fields exist
      if ! python3 -c "
import json, sys
try:
    with open('$scope_file') as f:
        data = json.load(f)
    required = ['id', 'title', 'description', 'scope_type', 'status', 'hill_position']
    missing = [f for f in required if f not in data]
    if missing:
        print(f'ERROR: {scope_file} missing fields: {missing}')
        sys.exit(1)
    valid_types = ['frontend', 'backend', 'full-stack', 'infra', 'bug', 'spike']
    if data.get('scope_type') not in valid_types:
        print(f'ERROR: {scope_file} has invalid scope_type: {data.get(\"scope_type\")}')
        sys.exit(1)
    valid_statuses = ['shaped', 'in-progress', 'ready-for-qa', 'qa-done', 'shipped']
    if data.get('status') not in valid_statuses:
        print(f'ERROR: {scope_file} has invalid status: {data.get(\"status\")}')
        sys.exit(1)
except json.JSONDecodeError as e:
    print(f'ERROR: {scope_file} is invalid JSON: {e}')
    sys.exit(1)
" 2>/dev/null; then
        ERRORS=$((ERRORS + 1))
      fi
    fi
  done
fi

# ============================================
# STEP 2: Add your project-specific checks below
# ============================================

# Example: Type checking
# echo "🔧 Running type checker..."
# npx tsc --noEmit || ERRORS=$((ERRORS + 1))

# Example: Linting
# echo "🧹 Running linter..."
# npm run lint || ERRORS=$((ERRORS + 1))

# Example: Tests
# echo "🧪 Running tests..."
# npm test || ERRORS=$((ERRORS + 1))

# Example: Build verification
# echo "🏗️  Running build..."
# npm run build || ERRORS=$((ERRORS + 1))

# ============================================
# RESULT
# ============================================

if [ $ERRORS -eq 0 ]; then
  echo "✅ All verification checks passed."
  exit 0
else
  echo "❌ $ERRORS verification check(s) failed."
  exit 1
fi
