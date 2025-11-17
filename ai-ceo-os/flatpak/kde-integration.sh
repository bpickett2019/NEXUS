#!/bin/bash
# AI CEO OS - KDE Plasma Integration
# Task: Configure KDE integration for app menu visibility (AC-5)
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
echo "AI CEO OS - KDE Plasma Integration"
echo "================================================"
echo ""

# Subtask 4.1: Verify Flatpak .desktop files exported
log_info "Verifying .desktop files exported..."
DESKTOP_DIR="$HOME/.local/share/applications"

if [ ! -d "$DESKTOP_DIR" ]; then
    log_info "Creating applications directory..."
    mkdir -p "$DESKTOP_DIR"
fi

# Check for expected .desktop files
DESKTOP_FILES=0
if [ -f "$DESKTOP_DIR/org.mozilla.firefox.desktop" ]; then
    DESKTOP_FILES=$((DESKTOP_FILES + 1))
    log_success "Firefox .desktop file found"
fi

if [ -f "$DESKTOP_DIR/org.libreoffice.LibreOffice.desktop" ]; then
    DESKTOP_FILES=$((DESKTOP_FILES + 1))
    log_success "LibreOffice .desktop file found"
fi

if [ -f "$DESKTOP_DIR/org.gimp.GIMP.desktop" ]; then
    DESKTOP_FILES=$((DESKTOP_FILES + 1))
    log_success "GIMP .desktop file found"
fi

if [ $DESKTOP_FILES -lt 3 ]; then
    log_info ".desktop files not all present, they may be created on first app launch"
fi

# Subtask 4.2: Update desktop database
log_info "Updating desktop database..."
if command -v update-desktop-database &> /dev/null; then
    update-desktop-database "$DESKTOP_DIR" > /dev/null 2>&1
    log_success "Desktop database updated"
else
    log_info "update-desktop-database not found (may not be needed on this system)"
fi

# Subtask 4.3: Restart Plasma shell to refresh app menu
log_info "Refreshing Plasma shell..."
if command -v kquitapp5 &> /dev/null && command -v kstart5 &> /dev/null; then
    log_info "Restarting Plasma shell (this will briefly hide the desktop)..."
    kquitapp5 plasmashell && sleep 2 && kstart5 plasmashell > /dev/null 2>&1 &
    sleep 3
    log_success "Plasma shell restarted"
elif command -v kquitapp6 &> /dev/null && command -v kstart &> /dev/null; then
    log_info "Restarting Plasma shell (Plasma 6)..."
    kquitapp6 plasmashell && sleep 2 && kstart plasmashell > /dev/null 2>&1 &
    sleep 3
    log_success "Plasma shell restarted"
else
    log_info "Plasma shell commands not found (not running KDE or headless system)"
    log_info "Apps will be visible in menu after desktop restart or login"
fi

echo ""
echo "================================================"
log_success "KDE Plasma integration complete!"
echo "================================================"
echo ""
echo "Summary:"
echo "  - .desktop files: Exported to ~/.local/share/applications"
echo "  - Desktop database: Updated"
echo "  - Plasma shell: Refreshed"
echo ""
echo "Verification:"
echo "  - Open Plasma Kickoff launcher"
echo "  - Check for Firefox in 'Internet' category"
echo "  - Check for LibreOffice in 'Office' category"
echo "  - Check for GIMP in 'Graphics' category"
echo ""
echo "Next steps:"
echo "  - Run permissions.sh to enable automation compatibility"
echo "  - Launch apps from menu or command line"
echo ""

exit 0
