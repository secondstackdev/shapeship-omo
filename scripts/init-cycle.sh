#!/bin/bash
# init-cycle.sh — Initialize a new cycle from template
# Usage: ./scripts/init-cycle.sh <cycle-name>
# Example: ./scripts/init-cycle.sh cycle-2

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

CYCLE_NAME="$1"
TEMPLATE_DIR="$PROJECT_DIR/cycles/_template"
CYCLE_DIR="$PROJECT_DIR/cycles/$CYCLE_NAME"

if [ -d "$CYCLE_DIR" ]; then
  echo "❌ Cycle already exists: $CYCLE_NAME"
  exit 1
fi

echo "🚀 Initializing cycle: $CYCLE_NAME"

# Copy template
cp -r "$TEMPLATE_DIR" "$CYCLE_DIR"

# Create additional directories
mkdir -p "$CYCLE_DIR/scopes"
mkdir -p "$CYCLE_DIR/design"
mkdir -p "$CYCLE_DIR/progress"

START_DATE=$(date +%Y-%m-%d)
python3 << EOF
import json

with open('$CYCLE_DIR/cycle.json', 'r') as f:
    data = json.load(f)

data['name'] = '$CYCLE_NAME'
data['start_date'] = '$START_DATE'
data['status'] = 'active'

with open('$CYCLE_DIR/cycle.json', 'w') as f:
    json.dump(data, f, indent=2)
EOF

echo "✅ Cycle initialized: $CYCLE_DIR"
echo ""
echo "Next steps:"
echo "  1. Edit $CYCLE_DIR/pitch.md"
echo "  2. Create scope JSONs in $CYCLE_DIR/scopes/"
echo "  3. Run /work [scope-id] to start building"
