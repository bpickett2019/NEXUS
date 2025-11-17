#!/bin/bash
# Standalone burn-in loop for flaky test detection
# Usage: ./scripts/burn-in.sh [iterations]

ITERATIONS=${1:-10} # Default to 10 iterations

echo "🔥 Starting burn-in loop ($ITERATIONS iterations)..."
echo ""

FAILED=0

for i in $(seq 1 $ITERATIONS); do
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "🔥 Burn-in iteration $i/$ITERATIONS"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

  if npm run test:e2e; then
    echo "✅ Iteration $i passed"
  else
    echo "❌ Iteration $i FAILED"
    FAILED=$i
    break
  fi

  echo ""
done

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ $FAILED -eq 0 ]; then
  echo "✅ Burn-in COMPLETE: All $ITERATIONS iterations passed"
  echo "Tests are stable and non-flaky"
  exit 0
else
  echo "❌ Burn-in FAILED at iteration $FAILED/$ITERATIONS"
  echo "Tests are FLAKY - investigate and fix before merging"
  exit 1
fi
