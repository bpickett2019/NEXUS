#!/bin/bash
# AI CEO OS - Install Helper Scripts
# Story 003: Task 3 - Copy helper scripts to /usr/local/bin and make executable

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
echo "Installing AI CEO Automation Helper Scripts"
echo "========================================="

# Check if running with sufficient privileges
if [ "$EUID" -ne 0 ]; then
    log_error "This script must be run as root (use sudo)"
    exit 1
fi

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Task 3.1 & 3.2: Copy helper scripts to /usr/local/bin
log_info "Installing aiceo-screenshot..."
if cp "$SCRIPT_DIR/aiceo-screenshot" /usr/local/bin/aiceo-screenshot; then
    log_success "aiceo-screenshot copied to /usr/local/bin"
else
    log_error "Failed to copy aiceo-screenshot"
    exit 1
fi

log_info "Installing aiceo-input-helper..."
if cp "$SCRIPT_DIR/aiceo-input-helper" /usr/local/bin/aiceo-input-helper; then
    log_success "aiceo-input-helper copied to /usr/local/bin"
else
    log_error "Failed to copy aiceo-input-helper"
    exit 1
fi

# Task 3.3: Make helper scripts executable
log_info "Making scripts executable..."
chmod +x /usr/local/bin/aiceo-screenshot
chmod +x /usr/local/bin/aiceo-input-helper
log_success "Scripts are now executable"

# Verify installation
log_info "Verifying installation..."
if command -v aiceo-screenshot &> /dev/null; then
    echo "✓ aiceo-screenshot installed at $(command -v aiceo-screenshot)"
else
    log_error "aiceo-screenshot not found in PATH"
    exit 1
fi

if command -v aiceo-input-helper &> /dev/null; then
    echo "✓ aiceo-input-helper installed at $(command -v aiceo-input-helper)"
else
    log_error "aiceo-input-helper not found in PATH"
    exit 1
fi

echo ""
log_success "Helper scripts installed successfully!"
echo ""
echo "Available commands:"
echo "  aiceo-screenshot [output-path] [--region|--window]"
echo "  aiceo-input-helper {type|click|rightclick} [args]"
