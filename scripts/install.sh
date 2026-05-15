#!/bin/bash
# install.sh — Apply the ShapeShip harness to a project
# Usage: ./scripts/install.sh [project-dir]
# If no dir given, installs to current directory.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HARNESS_DIR="$(dirname "$SCRIPT_DIR")"
TARGET_DIR="${1:-.}"

# Resolve to absolute path
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

echo "🚢 ShapeShip OMO Harness Installer"
echo "==================================="
echo "Target: $TARGET_DIR"
echo "Harness: $HARNESS_DIR"
echo ""

# ─── Check prerequisites ────────────────────────────────────────

checkprereq() {
  if ! command -v "$1" &>/dev/null; then
    echo "❌ $1 is required but not installed."
    echo "   Install it with: $2"
    exit 1
  fi
}

checkprereq "node" "https://nodejs.org/"
checkprereq "git" "https://git-scm.com/"

# ─── Copy harness files ───────────────────────────────────────────

echo "📋 Copying harness files..."

# Skills
for skill in shape-up work-orchestration qa-orchestration qa-criteria retro-orchestration session-protocols frontend-design; do
  if [ -d "$HARNESS_DIR/.opencode/skills/$skill" ]; then
    mkdir -p "$TARGET_DIR/.opencode/skills/$skill"
    cp "$HARNESS_DIR/.opencode/skills/$skill/SKILL.md" "$TARGET_DIR/.opencode/skills/$skill/SKILL.md"
    echo "  ✅ skills/$skill/SKILL.md"
  fi
done

# Commands
for cmd in shape work qa retro; do
  if [ -f "$HARNESS_DIR/.opencode/command/$cmd.md" ]; then
    mkdir -p "$TARGET_DIR/.opencode/command"
    cp "$HARNESS_DIR/.opencode/command/$cmd.md" "$TARGET_DIR/.opencode/command/$cmd.md"
    echo "  ✅ command/$cmd.md"
  fi
done

# Config (merge, don't overwrite)
if [ -f "$TARGET_DIR/.opencode/opencode.json" ]; then
  echo "  ⚠️  .opencode/opencode.json already exists — merging commands"
  echo "  ℹ️  You may need to manually merge the command definitions."
  echo "  ℹ️  See harness .opencode/opencode.json for reference."
else
  cp "$HARNESS_DIR/.opencode/opencode.json" "$TARGET_DIR/.opencode/opencode.json"
  echo "  ✅ opencode.json"
fi

# State tools plugin src
if [ -d "$HARNESS_DIR/.opencode/plugin" ]; then
  mkdir -p "$TARGET_DIR/.opencode/plugin"
  cp -r "$HARNESS_DIR/.opencode/plugin/src" "$TARGET_DIR/.opencode/plugin/src"
  cp "$HARNESS_DIR/.opencode/plugin/package.json" "$TARGET_DIR/.opencode/plugin/package.json"
  cp "$HARNESS_DIR/.opencode/plugin/tsconfig.json" "$TARGET_DIR/.opencode/plugin/tsconfig.json"
  echo "  ✅ plugin/ (state tools)"
fi

# Project template files
for file in AGENTS.md product.md architecture.md verify.sh; do
  if [ -f "$HARNESS_DIR/$file" ] && [ ! -f "$TARGET_DIR/$file" ]; then
    cp "$HARNESS_DIR/$file" "$TARGET_DIR/$file"
    echo "  ✅ $file (template — edit with your project details)"
  else
    echo "  ⏭️  $file already exists, skipping"
  fi
done

# Scripts
for script in create-progress-note.sh init-cycle.sh mirror-learnings.sh update-scope.sh; do
  if [ -f "$HARNESS_DIR/scripts/$script" ]; then
    mkdir -p "$TARGET_DIR/scripts"
    cp "$HARNESS_DIR/scripts/$script" "$TARGET_DIR/scripts/$script"
    chmod +x "$TARGET_DIR/scripts/$script"
    echo "  ✅ scripts/$script"
  fi
done

# Cycle templates
if [ ! -d "$TARGET_DIR/cycles/_template" ]; then
  cp -r "$HARNESS_DIR/cycles/_template" "$TARGET_DIR/cycles/_template"
  echo "  ✅ cycles/_template/"
else
  echo "  ⏭️  cycles/_template/ already exists, skipping"
fi

# Add .shapeship/ to .gitignore
if [ -f "$TARGET_DIR/.gitignore" ]; then
  if ! grep -q ".shapeship" "$TARGET_DIR/.gitignore" 2>/dev/null; then
    echo -e "\n# ShapeShip state\n.shapeship/" >> "$TARGET_DIR/.gitignore"
    echo "  ✅ .gitignore updated with .shapeship/"
  else
    echo "  ⏭️  .shapeship/ already in .gitignore"
  fi
else
  echo ".shapeship/" > "$TARGET_DIR/.gitignore"
  echo "  ✅ .gitignore created with .shapeship/"
fi

# Add .opencode/ to .gitignore (skills and commands are checked in, but state/node_modules shouldn't be)
if ! grep -q ".shapeship" "$TARGET_DIR/.gitignore" 2>/dev/null || ! grep -q ".opencode/node_modules" "$TARGET_DIR/.gitignore" 2>/dev/null; then
  echo -e "\n# OpenCode\n.opencode/node_modules/\n.opencode/plugins/" >> "$TARGET_DIR/.gitignore"
fi

echo ""
echo "✅ Harness installed!"
echo ""
echo "Next steps:"
echo "  1. Edit AGENTS.md with your project details"
echo "  2. Edit product.md with your product vision"
echo "  3. Edit architecture.md with your tech stack"
echo "  4. Edit verify.sh with your project's verification steps"
echo "  5. Install the state tools plugin: cd .opencode/plugin && npm install && npm run build"
echo "  6. Run ./scripts/init-cycle.sh cycle-1"
echo "  7. Start shaping: /shape --new-project"