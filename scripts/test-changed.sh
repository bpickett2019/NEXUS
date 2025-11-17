#!/bin/bash
# Run only tests for changed files (selective testing)
# Usage: ./scripts/test-changed.sh

set -e

echo "🔍 Detecting changed files..."

# Get changed files from last commit
CHANGED_FILES=$(git diff --name-only HEAD~1 2>/dev/null || git diff --name-only --cached)

if [ -z "$CHANGED_FILES" ]; then
  echo "⚠️  No changed files detected"
  echo "Running full test suite..."
  npm run test:e2e
  exit 0
fi

echo "Changed files:"
echo "$CHANGED_FILES" | sed 's/^/  - /'
echo ""

# Check if frontend files changed
if echo "$CHANGED_FILES" | grep -q "frontend/"; then
  echo "🌐 Frontend changes detected - running E2E tests..."
  npm run test:e2e
  exit 0
fi

# Check if backend files changed
if echo "$CHANGED_FILES" | grep -q "backend/"; then
  echo "🔧 Backend changes detected - running API tests..."
  npm run test:api
  exit 0
fi

# Check if test files changed
if echo "$CHANGED_FILES" | grep -q "tests/"; then
  echo "🧪 Test files changed - running full suite..."
  npm run test:e2e
  npm run test:api
  exit 0
fi

# Check if infrastructure files changed
if echo "$CHANGED_FILES" | grep -qE "(package.json|playwright.config|\.github/)"; then
  echo "⚙️  Infrastructure changes detected - running full suite..."
  npm run test:e2e
  npm run test:api
  exit 0
fi

echo "✅ No test-affecting changes detected"
echo "Skipping tests (will run full suite on merge)"
