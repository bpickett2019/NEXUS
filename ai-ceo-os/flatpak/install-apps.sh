#!/bin/bash
# AI CEO OS - Test Applications Installation
# Task: Install test applications (AC-3, AC-4)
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
echo "AI CEO OS - Test Applications Installation"
echo "================================================"
echo ""

# Subtask 3.1: Install Firefox
log_info "Installing Firefox..."
sudo flatpak install -y flathub org.mozilla.firefox > /dev/null 2>&1
log_success "Firefox installed"

# Subtask 3.2: Install LibreOffice
log_info "Installing LibreOffice (this may take a few minutes)..."
sudo flatpak install -y flathub org.libreoffice.LibreOffice > /dev/null 2>&1
log_success "LibreOffice installed"

# Subtask 3.3: Install GIMP
log_info "Installing GIMP..."
sudo flatpak install -y flathub org.gimp.GIMP > /dev/null 2>&1
log_success "GIMP installed"

# Subtask 3.4: Verify installations
log_info "Verifying installations..."
APP_COUNT=$(flatpak list --app | wc -l)

if [ "$APP_COUNT" -ge 3 ]; then
    log_success "Found $APP_COUNT applications installed"
else
    log_error "Expected at least 3 apps, found $APP_COUNT"
    exit 1
fi

# Check each specific app
APPS=("org.mozilla.firefox" "org.libreoffice.LibreOffice" "org.gimp.GIMP")
for app in "${APPS[@]}"; do
    if flatpak list --app | grep -q "$app"; then
        log_success "$app verified"
    else
        log_error "$app not found in installed applications"
        exit 1
    fi
done

echo ""
echo "================================================"
log_success "Test applications installation complete!"
echo "================================================"
echo ""
echo "Installed Applications:"
echo "  - Firefox (org.mozilla.firefox)"
echo "  - LibreOffice (org.libreoffice.LibreOffice)"
echo "  - GIMP (org.gimp.GIMP)"
echo ""
echo "Launch apps with:"
echo "  flatpak run org.mozilla.firefox"
echo "  flatpak run org.libreoffice.LibreOffice"
echo "  flatpak run org.gimp.GIMP"
echo ""
echo "Next steps:"
echo "  - Run kde-integration.sh to configure application menu"
echo "  - Run permissions.sh to enable automation compatibility"
echo ""

exit 0
