#!/bin/bash
# Task 1: Install KWin and Plasma Desktop packages
# AC: #1 (kwin_wayland process), #2 (SDDM), #3 (konsole), #4 (XWayland)
# This script installs Wayland desktop environment components

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# Task 1: Install KWin and Plasma Desktop packages
log_info "━━━ Task 1: Install KWin and Plasma Desktop ━━━"

# Subtask 1.1: Install plasma-desktop, kwin, sddm, konsole via apt
log_info "Subtask 1.1: Installing KDE Plasma Desktop packages..."
log_info "Packages: plasma-desktop kwin sddm konsole plasma-workspace"

# Update package lists first
apt-get update

# Install core Plasma desktop packages
# plasma-desktop: Minimal KDE Plasma desktop environment
# kwin: KWin window manager (includes Wayland compositor)
# sddm: Simple Desktop Display Manager for auto-login
# konsole: Terminal emulator for testing GUI apps (AC-002-03)
# plasma-workspace: Plasma session management
apt-get install -y \
    plasma-desktop \
    kwin \
    sddm \
    konsole \
    plasma-workspace

log_info "✓ Plasma Desktop packages installed"

# Subtask 1.2: Install xwayland for X11 app compatibility (AC: #4)
log_info "Subtask 1.2: Installing XWayland for X11 compatibility..."

apt-get install -y xwayland

log_info "✓ XWayland installed (AC-002-04)"

# Subtask 1.3: Verify package installation and dependencies resolved
log_info "Subtask 1.3: Verifying package installation..."

# Check if key packages are installed
REQUIRED_PACKAGES=(
    "plasma-desktop"
    "kwin"
    "sddm"
    "konsole"
    "xwayland"
    "plasma-workspace"
)

VERIFICATION_FAILED=0

for pkg in "${REQUIRED_PACKAGES[@]}"; do
    if dpkg -l | grep -q "^ii  ${pkg} "; then
        log_info "  ✓ ${pkg} installed"
    else
        log_warn "  ✗ ${pkg} NOT installed"
        VERIFICATION_FAILED=1
    fi
done

# Check if KWin Wayland binary exists
if [ -f /usr/bin/kwin_wayland ]; then
    log_info "  ✓ kwin_wayland binary present"
else
    log_warn "  ✗ kwin_wayland binary NOT found"
    VERIFICATION_FAILED=1
fi

# Check if SDDM binary exists
if [ -f /usr/bin/sddm ]; then
    log_info "  ✓ sddm binary present"
else
    log_warn "  ✗ sddm binary NOT found"
    VERIFICATION_FAILED=1
fi

if [ ${VERIFICATION_FAILED} -eq 0 ]; then
    log_info "✓ All packages verified successfully"
else
    log_warn "⚠ Some packages failed verification"
    exit 1
fi

log_info "━━━ Task 1 Complete: KWin and Plasma Desktop Installed ━━━"
