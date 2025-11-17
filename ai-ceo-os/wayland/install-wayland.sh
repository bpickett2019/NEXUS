#!/bin/bash
# KWin + Wayland Stack Installation Orchestrator
# Story 002: Main installer that executes all tasks in sequence
# Run this script to install and configure the complete Wayland desktop

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "AI CEO OS - Story 002: KWin + Wayland Stack"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

log_info "Starting Wayland desktop environment installation..."
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    log_error "This script must be run as root"
    exit 1
fi

# Check Story 001 dependency: user 'aiceo' must exist
if ! id -u aiceo > /dev/null 2>&1; then
    log_error "User 'aiceo' does not exist. Story 001 must be completed first."
    exit 1
fi
log_info "✓ Story 001 dependency satisfied (user 'aiceo' exists)"
echo ""

# Task 1: Install KWin and Plasma Desktop packages
log_info "━━━ Executing Task 1: Install KWin and Plasma Desktop ━━━"
if [ -f "${SCRIPT_DIR}/04-install-wayland.sh" ]; then
    bash "${SCRIPT_DIR}/04-install-wayland.sh"
    log_info "✓ Task 1 completed successfully"
else
    log_error "Task 1 script not found: ${SCRIPT_DIR}/04-install-wayland.sh"
    exit 1
fi
echo ""

# Task 2: Configure SDDM auto-login
log_info "━━━ Executing Task 2: Configure SDDM Auto-Login ━━━"
if [ -f "${SCRIPT_DIR}/05-configure-sddm.sh" ]; then
    bash "${SCRIPT_DIR}/05-configure-sddm.sh"
    log_info "✓ Task 2 completed successfully"
else
    log_error "Task 2 script not found: ${SCRIPT_DIR}/05-configure-sddm.sh"
    exit 1
fi
echo ""

# Task 3: Configure Wayland session and KWin
log_info "━━━ Executing Task 3: Configure Wayland Session and KWin ━━━"
if [ -f "${SCRIPT_DIR}/06-configure-wayland-session.sh" ]; then
    bash "${SCRIPT_DIR}/06-configure-wayland-session.sh"
    log_info "✓ Task 3 completed successfully"
else
    log_error "Task 3 script not found: ${SCRIPT_DIR}/06-configure-wayland-session.sh"
    exit 1
fi
echo ""

# Task 4: Run validation tests
log_info "━━━ Executing Task 4: Validation Tests ━━━"
if [ -f "${SCRIPT_DIR}/test-wayland.sh" ]; then
    log_info "Running validation tests..."
    if bash "${SCRIPT_DIR}/test-wayland.sh"; then
        log_info "✓ Task 4 completed: All tests passed"
    else
        log_warn "⚠ Task 4: Some tests failed (expected if not in active session)"
        log_warn "  Full validation requires system reboot and active desktop session"
    fi
else
    log_error "Test script not found: ${SCRIPT_DIR}/test-wayland.sh"
    exit 1
fi
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Story 002: KWin + Wayland Stack - Installation Complete"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

log_info "Installation Summary:"
log_info "  ✓ KWin and Plasma Desktop packages installed"
log_info "  ✓ SDDM auto-login configured for user 'aiceo'"
log_info "  ✓ Wayland session environment configured"
log_info "  ✓ Screensaver and power management disabled"
log_info "  ✓ Validation tests executed"
echo ""

log_warn "━━━ Next Steps ━━━"
log_info "1. Reboot the system to start the graphical session:"
log_info "   sudo reboot"
echo ""
log_info "2. After reboot, system will:"
log_info "   - Auto-login as user 'aiceo'"
log_info "   - Start KWin Wayland compositor"
log_info "   - Launch Plasma Desktop"
log_info "   - No password prompt required"
echo ""
log_info "3. Verify Wayland session after boot:"
log_info "   /home/aiceo/.local/bin/verify-wayland.sh"
echo ""
log_info "4. Run full validation tests:"
log_info "   ${SCRIPT_DIR}/test-wayland.sh"
echo ""

log_info "━━━ Installation Complete ━━━"
