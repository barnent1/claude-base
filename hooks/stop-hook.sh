#!/bin/bash

# Stop Hook - Quality Gate Before Completion
# Inspired by Ralph Wiggum plugin - prevents claiming completion until all quality checks pass
# This hook runs before Claude claims a task is complete

set -e

echo "🔍 Running quality gate checks before completion..."

# Check if we're in a Node.js project
if [ ! -f "package.json" ]; then
  echo "⚠️  No package.json found - skipping quality checks"
  exit 0
fi

FAILED=0

# 1. TypeScript Build Check
echo ""
echo "📦 Checking TypeScript build..."
if npm run build > /dev/null 2>&1; then
  echo "✅ TypeScript build successful"
else
  echo "❌ TypeScript build failed"
  FAILED=1
fi

# 2. Linting Check
echo ""
echo "🔎 Running linter..."
if npm run lint > /dev/null 2>&1; then
  echo "✅ Linting passed"
else
  echo "❌ Linting failed"
  FAILED=1
fi

# 3. Unit/Integration Tests
echo ""
echo "🧪 Running unit and integration tests..."
if npm test > /dev/null 2>&1; then
  echo "✅ Unit/integration tests passed"
else
  echo "❌ Unit/integration tests failed"
  FAILED=1
fi

# 4. E2E Critical Path Tests (if Playwright is configured)
if [ -f "playwright.config.ts" ] || [ -f "playwright.config.js" ]; then
  echo ""
  echo "🎭 Running critical path E2E tests..."
  if npx playwright test --grep @critical > /dev/null 2>&1; then
    echo "✅ Critical path tests passed"
  else
    echo "❌ Critical path tests failed"
    FAILED=1
  fi
fi

# Summary
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ $FAILED -eq 0 ]; then
  echo "✅ All quality checks passed!"
  echo "✅ Ready for Glen's review"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  exit 0
else
  echo "❌ Quality checks failed!"
  echo "❌ Fix issues before claiming completion"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo ""
  echo "Run '/verify' command for detailed failure information"
  exit 1
fi
