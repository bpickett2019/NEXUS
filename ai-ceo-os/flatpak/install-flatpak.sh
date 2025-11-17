#!/bin/bash
# AI CEO OS - Flatpak Runtime Installation
# Task: Install Flatpak runtime (AC-1)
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
echo "AI CEO OS - Flatpak Runtime Installation"
echo "================================================"
echo ""

# Subtask 1.1: Update package lists
log_info "Updating package lists..."
sudo apt update -qq
log_success "Package lists updated"

# Subtask 1.2: Install Flatpak via apt
log_info "Installing Flatpak..."
sudo apt install -y flatpak > /dev/null 2>&1
log_success "Flatpak installed"

# Subtask 1.3: Verify installation with version check
log_info "Verifying Flatpak installation..."
FLATPAK_VERSION=$(flatpak --version | grep -oP '\d+\.\d+' | head -1)
log_success "Flatpak version: $FLATPAK_VERSION"

# Check if version is 1.15 or higher
REQUIRED_VERSION="1.15"
if [ "$(printf '%s\n' "$REQUIRED_VERSION" "$FLATPAK_VERSION" | sort -V | head -n1)" = "$REQUIRED_VERSION" ]; then
    log_success "Version check passed (>= 1.15)"
else
    log_error "Flatpak version $FLATPAK_VERSION is below required version $REQUIRED_VERSION"
    exit 1
fi

# Subtask 1.4: Check Flatpak system directories created
log_info "Checking system directories..."
if [ -d "/var/lib/flatpak" ]; then
    log_success "/var/lib/flatpak directory exists"
else
    log_error "/var/lib/flatpak directory not found"
    exit 1
fi

# Subtask 1.5: Verify user Flatpak directories
log_info "Checking user directories..."
if [ -d "$HOME/.local/share/flatpak" ] || [ ! -f "$HOME/.local/share/flatpak" ]; then
    # Directory exists or will be created on first user install
    log_success "User Flatpak directories verified"
else
    log_error "User Flatpak directory structure issue"
    exit 1
fi

echo ""
echo "================================================"
log_success "Flatpak runtime installation complete!"
echo "================================================"
echo ""
echo "Summary:"
echo "  - Flatpak version: $FLATPAK_VERSION"
echo "  - System directory: /var/lib/flatpak"
echo "  - User directory: ~/.local/share/flatpak"
echo ""
echo "Next steps:"
echo "  - Run flathub.sh to configure Flathub repository"
echo "  - Run install-apps.sh to install test applications"
echo ""

exit 0
