#!/bin/bash

# Post-Tool-Use Hook - Auto-formatting & Linting
# Runs after successful tool use to maintain code quality
# Auto-formats code with Prettier and fixes ESLint issues

# Only run for Edit and Write tools
TOOL_NAME="${CLAUDE_TOOL_NAME:-}"
if [ "$TOOL_NAME" != "Edit" ] && [ "$TOOL_NAME" != "Write" ]; then
  exit 0
fi

# Check if we're in a Node.js project
if [ ! -f "package.json" ]; then
  exit 0
fi

echo "🔧 Running auto-formatting..."

# Run Prettier if available
if command -v npx prettier > /dev/null 2>&1; then
  if [ -f ".prettierrc" ] || [ -f ".prettierrc.json" ] || [ -f "prettier.config.js" ]; then
    echo "  ↳ Running Prettier..."
    npx prettier --write . > /dev/null 2>&1 || true
  fi
fi

# Run ESLint auto-fix if available
if [ -f ".eslintrc.js" ] || [ -f ".eslintrc.json" ] || [ -f "eslint.config.js" ]; then
  echo "  ↳ Running ESLint auto-fix..."
  npm run lint -- --fix > /dev/null 2>&1 || true
fi

echo "✅ Auto-formatting complete"

exit 0
