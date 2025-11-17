#!/bin/bash
# AI CEO OS - Automation Compatibility Permissions
# Task: Configure automation permissions (AC-6)
# Version: 1.0.0

set -e

# Color codes for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${YELLOW}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

echo "================================================"
echo "AI CEO OS - Automation Permissions Configuration"
echo "================================================"
echo ""

# Subtask 5.1 & 5.2 & 5.3: Grant accessibility permissions and override sandbox restrictions
log_info "Configuring global Flatpak permissions for automation..."
log_info "Permissions: accessibility, Wayland socket, X11 socket"

sudo flatpak override --talk-name=org.a11y.Bus --socket=wayland --socket=x11

log_success "Global permissions configured"

# Apply permissions to specific test apps as well
APPS=("org.mozilla.firefox" "org.libreoffice.LibreOffice" "org.gimp.GIMP")

for app in "${APPS[@]}"; do
    log_info "Applying permissions to $app..."
    sudo flatpak override "$app" --talk-name=org.a11y.Bus --socket=wayland --socket=x11 > /dev/null 2>&1 || true
done

log_success "Application-specific permissions applied"

# Verify permissions are set
log_info "Verifying permissions..."
OVERRIDE_OUTPUT=$(flatpak override --show 2>/dev/null || echo "")

if echo "$OVERRIDE_OUTPUT" | grep -q "org.a11y.Bus"; then
    log_success "Accessibility permission verified"
else
    log_info "Global accessibility permission not shown (may be app-specific)"
fi

echo ""
echo "================================================"
log_success "Automation permissions configuration complete!"
echo "================================================"
echo ""
echo "Configured Permissions:"
echo "  - org.a11y.Bus: Accessibility API access (ydotool)"
echo "  - socket=wayland: Wayland display access"
echo "  - socket=x11: X11/XWayland fallback"
echo ""
echo "Security Note:"
echo "  These permissions reduce Flatpak sandbox isolation"
echo "  Acceptable for dedicated agent VMs"
echo "  NOT recommended for general desktop use"
echo ""
echo "Automation Compatibility:"
echo "  - ydotool can inject input into Flatpak apps"
echo "  - grim can capture screenshots of Flatpak windows"
echo "  - Full automation toolchain compatible"
echo ""
echo "Next steps:"
echo "  - Test automation with test-flatpak.sh"
echo "  - Verify ydotool input injection works"
echo "  - Verify grim screenshot capture works"
echo ""

exit 0
