#!/bin/bash
# mirror-learnings.sh — Mirror .sisyphus notepads to cycle learnings
# Usage: ./scripts/mirror-learnings.sh [cycle-name]
# If no cycle specified, uses most recent cycle

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

CYCLE_NAME="${1:-}"

# Find cycle directory
if [ -z "$CYCLE_NAME" ]; then
  CYCLE_DIR=$(find "$PROJECT_DIR/cycles" -name "cycle.json" -not -path "*/_template/*" -not -path "*/_example/*" -printf '%T@ %p\n' | sort -n | tail -1 | cut -d' ' -f2 | xargs dirname)
else
  CYCLE_DIR="$PROJECT_DIR/cycles/$CYCLE_NAME"
fi

if [ ! -d "$CYCLE_DIR" ]; then
  echo "❌ Cycle not found: $CYCLE_NAME"
  exit 1
fi

LEARNINGS_DIR="$CYCLE_DIR/learnings"
NOTEPADS_DIR="$PROJECT_DIR/.sisyphus/notepads"

if [ ! -d "$NOTEPADS_DIR" ]; then
  echo "ℹ️  No notepads directory found. Nothing to mirror."
  exit 0
fi

echo "🔄 Mirroring learnings to: $LEARNINGS_DIR"

for notepad_dir in "$NOTEPADS_DIR"/*/; do
  if [ ! -d "$notepad_dir" ]; then
    continue
  fi
  
  learnings_file="$notepad_dir/learnings.md"
  if [ ! -f "$learnings_file" ]; then
    continue
  fi
  
  plan_name=$(basename "$notepad_dir")
  echo "  📓 Processing: $plan_name"
  
  # Parse learnings and append to appropriate files
  # This is a simple implementation — could be enhanced with structured parsing
  
  while IFS= read -r line; do
    if [[ $line == *"convention"* ]] || [[ $line == *"pattern"* ]]; then
      echo -e "\n## $(date +%Y-%m-%d) — $plan_name\n$line" >> "$LEARNINGS_DIR/conventions.md"
    elif [[ $line == *"gotcha"* ]] || [[ $line == *"trap"* ]] || [[ $line == *"caution"* ]]; then
      echo -e "\n## $(date +%Y-%m-%d) — $plan_name\n$line" >> "$LEARNINGS_DIR/gotchas.md"
    elif [[ $line == *"decision"* ]] || [[ $line == *"chose"* ]] || [[ $line == *"opted"* ]]; then
      echo -e "\n## $(date +%Y-%m-%d) — $plan_name\n$line" >> "$LEARNINGS_DIR/decisions.md"
    fi
  done < "$learnings_file"
done

echo "✅ Learnings mirrored successfully"
