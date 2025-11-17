#!/bin/bash
# AI CEO OS - Flathub Repository Configuration
# Task: Configure Flathub repository (AC-2)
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
echo "AI CEO OS - Flathub Repository Configuration"
echo "================================================"
echo ""

# Subtask 2.1 & 2.2: Add Flathub remote for system-wide installs
log_info "Adding Flathub remote..."
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
log_success "Flathub remote added"

# Subtask 2.3: Verify remote added
log_info "Verifying Flathub remote..."
if flatpak remotes | grep -q "flathub"; then
    log_success "Flathub remote found in configured remotes"
else
    log_error "Flathub remote not found in remote list"
    exit 1
fi

# Subtask 2.4: Test remote accessibility
log_info "Testing remote accessibility..."
if flatpak search firefox > /dev/null 2>&1; then
    log_success "Flathub remote is accessible (search works)"
else
    log_error "Cannot access Flathub remote"
    exit 1
fi

# Subtask 2.5: Update Flathub metadata
log_info "Updating Flathub metadata..."
sudo flatpak update --appstream > /dev/null 2>&1
log_success "Flathub metadata updated"

echo ""
echo "================================================"
log_success "Flathub repository configuration complete!"
echo "================================================"
echo ""
echo "Summary:"
echo "  - Flathub remote: Configured and accessible"
echo "  - Repository URL: https://dl.flathub.org/repo/"
echo "  - Available apps: 18,000+"
echo ""
echo "Next steps:"
echo "  - Run install-apps.sh to install test applications"
echo "  - Use 'flatpak search <app-name>' to find applications"
echo ""

exit 0
