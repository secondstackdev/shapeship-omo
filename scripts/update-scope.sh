#!/bin/bash
# update-scope.sh — Update scope JSON fields
# Usage: ./scripts/update-scope.sh <scope-id> <field> <value>
# Example: ./scripts/update-scope.sh pulse-auth hill_position 0.5

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

SCOPE_ID="$1"
FIELD="$2"
VALUE="$3"

# Find the scope JSON file
SCOPE_FILE=$(find "$PROJECT_DIR/cycles" -name "${SCOPE_ID}.json" -path "*/scopes/*" | head -1)

if [ -z "$SCOPE_FILE" ]; then
  echo "❌ Scope file not found for: $SCOPE_ID"
  exit 1
fi

echo "📝 Updating $FIELD in $SCOPE_FILE"

# Use Python for JSON manipulation
python3 << EOF
import json
import sys

with open('$SCOPE_FILE', 'r') as f:
    data = json.load(f)

# Handle nested fields (e.g., project_context.is_mvp_scope)
if '.' in '$FIELD':
    parts = '$FIELD'.split('.')
    target = data
    for part in parts[:-1]:
        target = target[part]
    target[parts[-1]] = $VALUE
else:
    data['$FIELD'] = $VALUE

with open('$SCOPE_FILE', 'w') as f:
    json.dump(data, f, indent=2)

print(f"✅ Updated {data['id']}: $FIELD = $VALUE")
EOF
