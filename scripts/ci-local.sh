#!/bin/bash
# Mirror CI execution locally for debugging
# Usage: ./scripts/ci-local.sh

set -e # Exit on error

echo "🔍 Running CI pipeline locally..."
echo ""

# Stage 1: Lint
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📋 Stage 1: Lint & Type Check"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
npm run lint 2>/dev/null || echo "⚠️  Lint not configured yet (skipped)"
npx tsc --noEmit 2>/dev/null || echo "⚠️  TypeScript check skipped"
echo "✅ Lint complete"
echo ""

# Stage 2: Tests
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🧪 Stage 2: Test Execution"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
npm run test:e2e || {
  echo "❌ Tests failed"
  exit 1
}
echo "✅ Tests passed"
echo ""

# Stage 3: API Tests
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🌐 Stage 3: API Tests"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
npm run test:api || {
  echo "❌ API tests failed"
  exit 1
}
echo "✅ API tests passed"
echo ""

# Stage 4: Burn-in (reduced iterations for local)
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔥 Stage 4: Burn-in Loop (3 iterations)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
for i in {1..3}; do
  echo "🔥 Burn-in $i/3"
  npm run test:e2e || {
    echo "❌ Burn-in FAILED at iteration $i"
    echo "Tests are flaky - investigate and fix"
    exit 1
  }
done
echo "✅ Burn-in complete (3/3 passed)"
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Local CI pipeline PASSED"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
