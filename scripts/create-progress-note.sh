#!/bin/bash
# create-progress-note.sh — Create a progress note from template
# Usage: ./scripts/create-progress-note.sh <scope-id> <brief-description>
# Example: ./scripts/create-progress-note.sh pulse-auth "oauth-flow-complete"

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

SCOPE_ID="$1"
BRIEF="$2"
DATE=$(date +%Y-%m-%d)

# Find current cycle
CYCLE_DIR=$(find "$PROJECT_DIR/cycles" -name "cycle.json" -not -path "*/_template/*" -not -path "*/_example/*" | head -1 | xargs dirname)

if [ -z "$CYCLE_DIR" ]; then
  echo "❌ No active cycle found"
  exit 1
fi

PROGRESS_DIR="$CYCLE_DIR/progress"
mkdir -p "$PROGRESS_DIR"

FILENAME="${DATE}-${SCOPE_ID}-${BRIEF}.md"
FILEPATH="$PROGRESS_DIR/$FILENAME"

cat > "$FILEPATH" << EOF
# Progress: $SCOPE_ID — ${BRIEF//-/ }
**Date:** $DATE
**Session:** $(date +%H:%M)

## What I Did
- [Work completed]

## State
- **Hill position:** [0.0–1.0]
- **Unknowns resolved:** [list]
- **Tasks completed:** [list]
- **New tasks discovered:** [list]

## Design Decisions
- [Any decisions made]

## Proposed Doc Updates
- [Updates suggested]

## What's Next
- [Next task]

## Flags
- [Anything requiring human attention]
EOF

echo "✅ Created progress note: $FILEPATH"
