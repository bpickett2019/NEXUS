#!/bin/bash
# AI CEO OS - Configure ydotool systemd service
# Story 003: Task 2 - Configure ydotool daemon to run at boot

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
echo "Configuring ydotool systemd service"
echo "========================================="

# Check if running with sufficient privileges
if [ "$EUID" -ne 0 ]; then
    log_error "This script must be run as root (use sudo)"
    exit 1
fi

# Task 2.1: Create systemd service file
log_info "Creating systemd service file at /etc/systemd/system/ydotool.service"

cat > /etc/systemd/system/ydotool.service << 'EOF'
[Unit]
Description=ydotool input automation daemon
After=graphical.target
Requires=graphical.target

[Service]
Type=simple
User=aiceo
Environment=HOME=/home/aiceo
ExecStart=/usr/bin/ydotoold
Restart=always
RestartSec=3

[Install]
WantedBy=graphical.target
EOF

log_success "Service file created"

# Task 2.2: Reload systemd daemon
log_info "Reloading systemd daemon..."
if systemctl daemon-reload; then
    log_success "systemd daemon reloaded"
else
    log_error "Failed to reload systemd daemon"
    exit 1
fi

# Task 2.3: Enable ydotool service at boot
log_info "Enabling ydotool service at boot..."
if systemctl enable ydotool; then
    log_success "ydotool service enabled"
else
    log_error "Failed to enable ydotool service"
    exit 1
fi

# Task 2.4: Start ydotool service immediately
log_info "Starting ydotool service..."
if systemctl start ydotool; then
    log_success "ydotool service started"
else
    log_error "Failed to start ydotool service"
    exit 1
fi

# Task 2.5: Verify service is running
log_info "Verifying service status..."
sleep 2  # Give service a moment to fully start

if systemctl is-active --quiet ydotool; then
    log_success "ydotool service is active and running"

    # Check for socket
    if [ -S "/run/user/1000/ydotool.sock" ]; then
        log_success "ydotool socket exists at /run/user/1000/ydotool.sock"
    else
        log_error "ydotool socket not found (may need user session to be active)"
    fi

    # Check for errors in journal
    if journalctl -u ydotool --no-pager -n 20 | grep -i error; then
        log_error "Errors found in ydotool service journal (see above)"
    else
        log_success "No errors in ydotool service journal"
    fi
else
    log_error "ydotool service is not running"
    echo ""
    echo "Service status:"
    systemctl status ydotool --no-pager || true
    echo ""
    echo "Recent journal entries:"
    journalctl -u ydotool --no-pager -n 20 || true
    exit 1
fi

echo ""
log_success "ydotool systemd service configured successfully!"
echo ""
echo "Service commands:"
echo "  systemctl status ydotool   - Check service status"
echo "  systemctl restart ydotool  - Restart service"
echo "  journalctl -u ydotool -f   - Follow service logs"
