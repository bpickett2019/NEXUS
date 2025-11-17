#!/bin/bash
# Task 2: Configure SDDM auto-login (AC: #2)
# Sets up SDDM display manager with auto-login for user 'aiceo'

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

# Task 2: Configure SDDM auto-login
log_info "━━━ Task 2: Configure SDDM Auto-Login ━━━"

# Verify user 'aiceo' exists (dependency from Story 001)
if ! id -u aiceo > /dev/null 2>&1; then
    log_error "User 'aiceo' does not exist. Story 001 dependency not met."
    exit 1
fi
log_info "✓ User 'aiceo' exists (Story 001 dependency satisfied)"

# Subtask 2.1: Edit /etc/sddm.conf to enable auto-login for user 'aiceo'
log_info "Subtask 2.1: Creating /etc/sddm.conf with auto-login configuration..."

# Create SDDM configuration with auto-login
# Using heredoc with single quotes to prevent variable interpolation vulnerabilities
cat > /etc/sddm.conf <<'EOF'
[Autologin]
# Auto-login user 'aiceo' for AI CEO OS automation
User=aiceo
# Use Plasma Wayland session (not X11)
Session=plasma

[General]
# Use Wayland display server (not X11)
DisplayServer=wayland

[Theme]
# Minimal theme for faster boot
Current=breeze

[Users]
# Minimum UID to show in user list
MinimumUid=1000
EOF

log_info "✓ /etc/sddm.conf created with auto-login for user 'aiceo'"

# Subtask 2.2: Set Wayland session as default (Session=plasma.desktop)
log_info "Subtask 2.2: Verifying Plasma Wayland session configuration..."

# Check if plasma wayland session file exists
if [ -f /usr/share/wayland-sessions/plasma.desktop ] || \
   [ -f /usr/share/wayland-sessions/plasmawayland.desktop ]; then
    log_info "✓ Plasma Wayland session file found"
else
    log_warn "⚠ Plasma Wayland session file not found in /usr/share/wayland-sessions/"
    log_warn "  This may be normal depending on package version"
fi

# Subtask 2.3: Enable sddm.service via systemd
log_info "Subtask 2.3: Enabling SDDM service..."

# Enable SDDM service to start at boot
systemctl enable sddm.service

# Set graphical.target as default (if not already set)
systemctl set-default graphical.target

log_info "✓ SDDM service enabled"
log_info "✓ graphical.target set as default boot target"

# Verify configuration
log_info "Verifying SDDM configuration..."

# Check if /etc/sddm.conf exists and has correct content
if [ -f /etc/sddm.conf ]; then
    if grep -q "User=aiceo" /etc/sddm.conf && \
       grep -q "Session=plasma" /etc/sddm.conf && \
       grep -q "DisplayServer=wayland" /etc/sddm.conf; then
        log_info "  ✓ /etc/sddm.conf configured correctly"
    else
        log_error "  ✗ /etc/sddm.conf missing required settings"
        exit 1
    fi
else
    log_error "  ✗ /etc/sddm.conf not found"
    exit 1
fi

# Check if SDDM service is enabled
if systemctl is-enabled sddm.service > /dev/null 2>&1; then
    log_info "  ✓ sddm.service is enabled"
else
    log_warn "  ⚠ sddm.service is not enabled"
fi

# Check if graphical.target is default
if systemctl get-default | grep -q "graphical.target"; then
    log_info "  ✓ graphical.target is default boot target"
else
    log_warn "  ⚠ graphical.target is not default boot target"
fi

log_info "━━━ Task 2 Complete: SDDM Auto-Login Configured ━━━"
log_info "AC-002-02: System will boot directly into Plasma Desktop with no password prompt"
