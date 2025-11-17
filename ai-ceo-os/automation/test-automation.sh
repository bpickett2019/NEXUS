#!/bin/bash
# AI CEO OS - Automation Toolchain Validation
# Story 003 Acceptance Criteria Test

set -e
TEST_DIR="/tmp/aiceo-test-$(date +%s)"
mkdir -p "$TEST_DIR"

echo "========================================="
echo "Story 003: Automation Toolchain Test"
echo "========================================="

# AC-1: ydotool daemon running
echo -n "AC-1: ydotool daemon running... "
if systemctl is-active --quiet ydotool; then
  echo "✓ PASS"
else
  echo "✗ FAIL"
  exit 1
fi

echo -n "AC-1: ydotool socket exists... "
if [ -S "/run/user/1000/ydotool.sock" ]; then
  echo "✓ PASS"
else
  echo "✗ FAIL (socket not found)"
  exit 1
fi

echo -n "AC-1: No errors in ydotool journal... "
if journalctl -u ydotool --no-pager -n 50 | grep -i error > /dev/null 2>&1; then
  echo "✗ FAIL (errors found in journal)"
  journalctl -u ydotool --no-pager -n 10
  exit 1
else
  echo "✓ PASS"
fi

# AC-2: Keyboard input injection (note: can't validate text entry without GUI app)
echo -n "AC-2: Keyboard input command available... "
if ydotool type --help &>/dev/null; then
  echo "✓ PASS"
else
  echo "✗ FAIL"
  exit 1
fi

echo -n "AC-2: No X11 display required for ydotool... "
if unset DISPLAY && ydotool type --help &>/dev/null; then
  echo "✓ PASS"
else
  echo "✗ FAIL"
  exit 1
fi

# AC-3: Mouse click injection (note: can't validate click without GUI app)
echo -n "AC-3: Mouse click command available... "
if ydotool click --help &>/dev/null; then
  echo "✓ PASS"
else
  echo "✗ FAIL"
  exit 1
fi

# AC-4: Screenshot capture
echo -n "AC-4: Screenshot capture (grim)... "
grim "$TEST_DIR/test-full.png" 2>/dev/null
FILE_SIZE=$(stat -c%s "$TEST_DIR/test-full.png" 2>/dev/null || echo "0")
if [ -f "$TEST_DIR/test-full.png" ] && [ "$FILE_SIZE" -gt 10240 ]; then
  echo "✓ PASS ($FILE_SIZE bytes)"
else
  echo "✗ FAIL (file missing or too small)"
  exit 1
fi

# AC-4: Region capture (requires slurp, but can't test interactively - just check command exists)
echo -n "AC-4: Region selection tool (slurp)... "
if command -v slurp &>/dev/null; then
  echo "✓ PASS"
else
  echo "✗ FAIL"
  exit 1
fi

# AC-5: Clipboard operations
echo -n "AC-5: Clipboard copy/paste... "
echo "test-clipboard-$(date +%s)" | wl-copy
sleep 0.5
CLIPBOARD_CONTENT=$(wl-paste)
if [[ "$CLIPBOARD_CONTENT" == test-clipboard-* ]]; then
  echo "✓ PASS"
else
  echo "✗ FAIL (clipboard mismatch)"
  exit 1
fi

# AC-6: No X11 dependencies
echo -n "AC-6: No X11 dependencies (ydotool)... "
if ! ldd "$(which ydotool)" 2>/dev/null | grep -iq x11; then
  echo "✓ PASS"
else
  echo "✗ FAIL (X11 dependency detected)"
  exit 1
fi

echo -n "AC-6: No X11 dependencies (grim)... "
if ! ldd "$(which grim)" 2>/dev/null | grep -iq x11; then
  echo "✓ PASS"
else
  echo "✗ FAIL (X11 dependency detected)"
  exit 1
fi

echo -n "AC-6: No X11 dependencies (wl-copy)... "
if ! ldd "$(which wl-copy)" 2>/dev/null | grep -iq x11; then
  echo "✓ PASS"
else
  echo "✗ FAIL (X11 dependency detected)"
  exit 1
fi

echo -n "AC-6: No X11 dependencies (slurp)... "
if ! ldd "$(which slurp)" 2>/dev/null | grep -iq x11; then
  echo "✓ PASS"
else
  echo "✗ FAIL (X11 dependency detected)"
  exit 1
fi

# Cleanup
rm -rf "$TEST_DIR"

echo "========================================="
echo "All tests passed! ✓"
echo "========================================="
exit 0
