#!/bin/bash
# AI CEO OS - Install VNC SSH Tunnel Helper Script
# Story 004: Task 3 - Install SSH tunnel helper to /usr/local/bin

set -euo pipefail

log_info() {
    echo "[INFO] $1"
}

log_success() {
    echo "[SUCCESS] $1"
}

log_error() {
    echo "[ERROR] $1" >&2
}

echo "========================================="
echo "Installing VNC SSH Tunnel Helper"
echo "========================================="

# Check if running with sufficient privileges
if [ "$EUID" -ne 0 ]; then
    log_error "This script must be run as root (use sudo)"
    exit 1
fi

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_SCRIPT="$SCRIPT_DIR/../scripts/aiceo-vnc-tunnel"

# Task 3.1: Create /usr/local/bin/aiceo-vnc-tunnel script
log_info "Installing aiceo-vnc-tunnel to /usr/local/bin..."

if [ ! -f "$SOURCE_SCRIPT" ]; then
    log_error "Source script not found at $SOURCE_SCRIPT"
    exit 1
fi

# Task 3.4: Make script executable (chmod +x)
cp "$SOURCE_SCRIPT" /usr/local/bin/aiceo-vnc-tunnel
chmod +x /usr/local/bin/aiceo-vnc-tunnel

log_success "aiceo-vnc-tunnel installed to /usr/local/bin/"

# Verify installation
if command -v aiceo-vnc-tunnel &>/dev/null; then
    log_success "aiceo-vnc-tunnel command is available"
else
    log_error "aiceo-vnc-tunnel command not found in PATH"
    exit 1
fi

# Task 3.5: Test script with sample SSH connection (help output)
log_info "Testing script..."

if aiceo-vnc-tunnel --help &>/dev/null || aiceo-vnc-tunnel 2>&1 | grep -q "Usage:"; then
    log_success "Script responds to commands correctly"
else
    log_error "Script test failed"
    exit 1
fi

echo "========================================="
log_success "VNC SSH Tunnel Helper installation complete!"
log_info "Usage: aiceo-vnc-tunnel <local-port> <remote-host>"
log_info "Example: aiceo-vnc-tunnel 5901 192.168.1.100"
echo "========================================="
