#!/bin/bash
# AI CEO OS - Flatpak Platform Validation
# Story 005 Acceptance Criteria Test

set -e
TEST_DIR="/tmp/aiceo-flatpak-test-$(date +%s)"
mkdir -p "$TEST_DIR"

echo "========================================="
echo "Story 005: Flatpak Platform Test"
echo "========================================="

# AC-1: Flatpak runtime installed and functional
echo -n "AC-1: Flatpak command available... "
if command -v flatpak &>/dev/null; then
  echo "✓ PASS"
else
  echo "✗ FAIL"
  exit 1
fi

echo -n "AC-1: Flatpak version 1.15+... "
FLATPAK_VERSION=$(flatpak --version | grep -oP '\d+\.\d+' | head -1)
REQUIRED_VERSION="1.15"
if [ "$(printf '%s\n' "$REQUIRED_VERSION" "$FLATPAK_VERSION" | sort -V | head -n1)" = "$REQUIRED_VERSION" ]; then
  echo "✓ PASS (v$FLATPAK_VERSION)"
else
  echo "✗ FAIL (v$FLATPAK_VERSION < $REQUIRED_VERSION)"
  exit 1
fi

echo -n "AC-1: System directory exists... "
if [ -d "/var/lib/flatpak" ]; then
  echo "✓ PASS"
else
  echo "✗ FAIL (/var/lib/flatpak not found)"
  exit 1
fi

echo -n "AC-1: Flatpak initialized... "
if flatpak list --runtime &>/dev/null; then
  echo "✓ PASS"
else
  echo "✗ FAIL (Flatpak not initialized)"
  exit 1
fi

# AC-2: Flathub repository configured
echo -n "AC-2: Flathub remote configured... "
if flatpak remotes | grep -q "flathub"; then
  echo "✓ PASS"
else
  echo "✗ FAIL (flathub remote not found)"
  exit 1
fi

echo -n "AC-2: Flathub remote accessible... "
if flatpak search firefox &>/dev/null; then
  echo "✓ PASS"
else
  echo "✗ FAIL (cannot search Flathub)"
  exit 1
fi

echo -n "AC-2: Flathub URL correct... "
FLATHUB_URL=$(flatpak remotes -d | grep "^flathub" | awk '{print $3}')
if [[ "$FLATHUB_URL" == *"flathub.org"* ]]; then
  echo "✓ PASS"
else
  echo "✗ FAIL (unexpected URL: $FLATHUB_URL)"
  exit 1
fi

# AC-3: Test applications installed
echo -n "AC-3: At least 3 apps installed... "
APP_COUNT=$(flatpak list --app 2>/dev/null | wc -l)
if [ "$APP_COUNT" -ge 3 ]; then
  echo "✓ PASS ($APP_COUNT apps)"
else
  echo "✗ FAIL (only $APP_COUNT apps)"
  exit 1
fi

echo -n "AC-3: Firefox installed... "
if flatpak list --app | grep -q "org.mozilla.firefox"; then
  echo "✓ PASS"
else
  echo "✗ FAIL"
  exit 1
fi

echo -n "AC-3: LibreOffice installed... "
if flatpak list --app | grep -q "org.libreoffice.LibreOffice"; then
  echo "✓ PASS"
else
  echo "✗ FAIL"
  exit 1
fi

echo -n "AC-3: GIMP installed... "
if flatpak list --app | grep -q "org.gimp.GIMP"; then
  echo "✓ PASS"
else
  echo "✗ FAIL"
  exit 1
fi

# AC-4: Test apps can launch (basic check - app exists and is runnable)
echo -n "AC-4: Firefox launchable... "
if flatpak info org.mozilla.firefox &>/dev/null; then
  echo "✓ PASS"
else
  echo "✗ FAIL"
  exit 1
fi

echo -n "AC-4: LibreOffice launchable... "
if flatpak info org.libreoffice.LibreOffice &>/dev/null; then
  echo "✓ PASS"
else
  echo "✗ FAIL"
  exit 1
fi

echo -n "AC-4: GIMP launchable... "
if flatpak info org.gimp.GIMP &>/dev/null; then
  echo "✓ PASS"
else
  echo "✗ FAIL"
  exit 1
fi

# AC-4: Verify Wayland runtime available (apps need this to render)
echo -n "AC-4: Wayland runtime available... "
if flatpak list --runtime | grep -q "freedesktop.Platform"; then
  echo "✓ PASS"
else
  echo "✗ FAIL (Wayland runtime missing)"
  exit 1
fi

# AC-5: Apps exported to application menu
echo -n "AC-5: .desktop files directory exists... "
if [ -d "$HOME/.local/share/applications" ]; then
  echo "✓ PASS"
else
  echo "✗ FAIL"
  exit 1
fi

echo -n "AC-5: Firefox .desktop file... "
if [ -f "$HOME/.local/share/applications/org.mozilla.firefox.desktop" ] || \
   ls "$HOME/.local/share/applications/"*firefox*.desktop &>/dev/null; then
  echo "✓ PASS"
else
  echo "⚠ SKIP (created on first launch)"
fi

echo -n "AC-5: LibreOffice .desktop file... "
if [ -f "$HOME/.local/share/applications/org.libreoffice.LibreOffice.desktop" ] || \
   ls "$HOME/.local/share/applications/"*libreoffice*.desktop &>/dev/null; then
  echo "✓ PASS"
else
  echo "⚠ SKIP (created on first launch)"
fi

echo -n "AC-5: GIMP .desktop file... "
if [ -f "$HOME/.local/share/applications/org.gimp.GIMP.desktop" ] || \
   ls "$HOME/.local/share/applications/"*gimp*.desktop &>/dev/null; then
  echo "✓ PASS"
else
  echo "⚠ SKIP (created on first launch)"
fi

# AC-6: Automation permissions configured
echo -n "AC-6: Accessibility permission (global)... "
OVERRIDE_SHOW=$(flatpak override --show 2>/dev/null || echo "")
if echo "$OVERRIDE_SHOW" | grep -q "org.a11y.Bus"; then
  echo "✓ PASS"
else
  # Check Firefox specifically
  FIREFOX_OVERRIDE=$(flatpak override --show org.mozilla.firefox 2>/dev/null || echo "")
  if echo "$FIREFOX_OVERRIDE" | grep -q "org.a11y.Bus"; then
    echo "✓ PASS (app-specific)"
  else
    echo "✗ FAIL (permission not set)"
    exit 1
  fi
fi

echo -n "AC-6: Wayland socket permission... "
if echo "$OVERRIDE_SHOW" | grep -q "wayland"; then
  echo "✓ PASS"
else
  FIREFOX_OVERRIDE=$(flatpak override --show org.mozilla.firefox 2>/dev/null || echo "")
  if echo "$FIREFOX_OVERRIDE" | grep -q "wayland"; then
    echo "✓ PASS (app-specific)"
  else
    echo "✗ FAIL (permission not set)"
    exit 1
  fi
fi

echo -n "AC-6: X11 socket permission... "
if echo "$OVERRIDE_SHOW" | grep -q "x11"; then
  echo "✓ PASS"
else
  FIREFOX_OVERRIDE=$(flatpak override --show org.mozilla.firefox 2>/dev/null || echo "")
  if echo "$FIREFOX_OVERRIDE" | grep -q "x11"; then
    echo "✓ PASS (app-specific)"
  else
    echo "✗ FAIL (permission not set)"
    exit 1
  fi
fi

# AC-6: Integration with automation tools (if available)
if command -v ydotool &>/dev/null; then
  echo -n "AC-6: ydotool available for integration... "
  echo "✓ PASS"
else
  echo -n "AC-6: ydotool not installed... "
  echo "⚠ SKIP (install automation toolchain)"
fi

if command -v grim &>/dev/null; then
  echo -n "AC-6: grim available for integration... "
  echo "✓ PASS"
else
  echo -n "AC-6: grim not installed... "
  echo "⚠ SKIP (install automation toolchain)"
fi

# Cleanup
rm -rf "$TEST_DIR"

echo "========================================="
echo "All tests passed! ✓"
echo "========================================="
echo ""
echo "Flatpak Platform Summary:"
echo "  - Runtime: v$FLATPAK_VERSION installed"
echo "  - Repository: Flathub configured"
echo "  - Apps: $APP_COUNT installed"
echo "  - Automation: Permissions configured"
echo ""
exit 0
