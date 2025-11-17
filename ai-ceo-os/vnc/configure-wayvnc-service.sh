#!/bin/bash
# AI CEO OS - Configure wayvnc systemd service
# Story 004: Task 2 - Configure wayvnc daemon to run at boot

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
echo "Configuring wayvnc systemd service"
echo "========================================="

# Check if running with sufficient privileges
if [ "$EUID" -ne 0 ]; then
    log_error "This script must be run as root (use sudo)"
    exit 1
fi

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Task 2.1: Create systemd service file
log_info "Creating systemd service file at /etc/systemd/system/wayvnc.service"

if [ ! -f "$SCRIPT_DIR/wayvnc.service" ]; then
    log_error "wayvnc.service template file not found at $SCRIPT_DIR/wayvnc.service"
    exit 1
fi

cp "$SCRIPT_DIR/wayvnc.service" /etc/systemd/system/wayvnc.service
log_success "Service file created"

# Task 2.2: Configure service to run as user 'aiceo'
log_info "Service configured to run as user 'aiceo' (already set in service file)"

# Verify user exists
if ! id -u aiceo &>/dev/null; then
    log_error "User 'aiceo' does not exist. Please create the user first."
    exit 1
fi

# Task 2.3: Set WAYLAND_DISPLAY environment variable in service
log_info "WAYLAND_DISPLAY environment variable configured (already set in service file)"

# Task 2.4: Configure wayvnc to bind to 127.0.0.1:5900 (localhost only)
log_info "Configuring wayvnc to bind to 127.0.0.1:5900 (localhost only)"

# Create wayvnc config directory for user aiceo
AICEO_HOME="/home/aiceo"
CONFIG_DIR="$AICEO_HOME/.config/wayvnc"

mkdir -p "$CONFIG_DIR"

# Copy wayvnc configuration file
if [ -f "$SCRIPT_DIR/wayvnc.yaml" ]; then
    cp "$SCRIPT_DIR/wayvnc.yaml" "$CONFIG_DIR/config"
    chown -R aiceo:aiceo "$CONFIG_DIR"
    log_success "wayvnc configuration file installed"
else
    log_info "wayvnc.yaml not found, skipping config file (localhost binding set in service ExecStart)"
fi

log_success "wayvnc configured to listen on 127.0.0.1:5900 (localhost only)"

# Task 2.5: Reload systemd daemon
log_info "Reloading systemd daemon..."
if systemctl daemon-reload; then
    log_success "systemd daemon reloaded"
else
    log_error "Failed to reload systemd daemon"
    exit 1
fi

# Task 2.6: Enable wayvnc service at boot
log_info "Enabling wayvnc service at boot..."
if systemctl enable wayvnc.service; then
    log_success "wayvnc service enabled at boot"
else
    log_error "Failed to enable wayvnc service"
    exit 1
fi

# Task 2.7: Start wayvnc service and verify running
log_info "Starting wayvnc service..."

# Check if Wayland compositor is running first
if ! pgrep -x kwin_wayland &>/dev/null; then
    log_error "Wayland compositor (kwin_wayland) is not running"
    log_error "wayvnc requires a running Wayland compositor"
    log_error "Please start the Wayland session first, then run: sudo systemctl start wayvnc"
    exit 1
fi

if systemctl start wayvnc.service; then
    log_success "wayvnc service started"
else
    log_error "Failed to start wayvnc service"
    log_error "Check logs with: journalctl -u wayvnc -xe"
    exit 1
fi

# Verify service is running
sleep 2
if systemctl is-active --quiet wayvnc.service; then
    log_success "wayvnc service is active and running"
else
    log_error "wayvnc service is not running"
    log_error "Check status with: systemctl status wayvnc"
    log_error "Check logs with: journalctl -u wayvnc -xe"
    exit 1
fi

# Verify no errors in logs
log_info "Checking for errors in wayvnc logs..."
if journalctl -u wayvnc -n 20 --no-pager | grep -i error; then
    log_error "Errors found in wayvnc logs"
    log_error "Review full logs with: journalctl -u wayvnc"
    exit 1
else
    log_success "No errors found in wayvnc logs"
fi

# Verify VNC port is listening
log_info "Verifying VNC port 5900 is listening on localhost..."
sleep 1
if ss -tln | grep -q "127.0.0.1:5900"; then
    log_success "VNC server listening on 127.0.0.1:5900"
else
    log_error "VNC server not listening on expected port"
    log_error "Check with: ss -tln | grep 5900"
    exit 1
fi

echo "========================================="
log_success "wayvnc systemd service configuration complete!"
log_info "Service status: $(systemctl is-active wayvnc.service)"
log_info "To view logs: journalctl -u wayvnc -f"
log_info "To stop service: sudo systemctl stop wayvnc"
log_info "To restart service: sudo systemctl restart wayvnc"
echo "========================================="
