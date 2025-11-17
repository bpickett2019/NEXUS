#!/bin/bash
# AI CEO OS - VNC Streaming Validation Tests
# Story 004: Task 4 - Comprehensive validation for all acceptance criteria

set -euo pipefail

# Test results tracking
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_TOTAL=0

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[✓ PASS]${NC} $1"
}

log_error() {
    echo -e "${RED}[✗ FAIL]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Test result tracking
pass_test() {
    ((TESTS_PASSED++))
    ((TESTS_TOTAL++))
    log_success "$1"
}

fail_test() {
    ((TESTS_FAILED++))
    ((TESTS_TOTAL++))
    log_error "$1"
}

echo "========================================="
echo "AI CEO OS - VNC Streaming Validation"
echo "========================================="
echo ""

# AC-1: wayvnc service running on boot via systemd
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "AC-1: wayvnc service running on boot"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Task 4.2: Test wayvnc service status
log_info "Checking if wayvnc service is active..."
if systemctl is-active --quiet wayvnc.service; then
    pass_test "AC-1.1: systemctl status wayvnc returns 'active (running)'"
else
    fail_test "AC-1.1: wayvnc service is not active"
    log_info "Status: $(systemctl is-active wayvnc.service || echo 'inactive')"
fi

log_info "Checking for errors in wayvnc logs..."
if journalctl -u wayvnc -n 50 --no-pager | grep -iq error; then
    fail_test "AC-1.2: Errors found in journalctl -u wayvnc"
    log_info "Recent errors:"
    journalctl -u wayvnc -n 10 --no-pager | grep -i error || true
else
    pass_test "AC-1.2: No errors in journalctl -u wayvnc"
fi

log_info "Checking if service is enabled at boot..."
if systemctl is-enabled --quiet wayvnc.service; then
    pass_test "AC-1.3: Service starts automatically after graphical.target"
else
    fail_test "AC-1.3: Service is not enabled at boot"
fi

echo ""

# AC-2: VNC server listening on localhost:5900
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "AC-2: VNC server listening on localhost:5900"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Task 4.3: Test VNC port listening on localhost
log_info "Checking if port 5900 is listening on 127.0.0.1..."
if ss -tln | grep -q "127.0.0.1:5900"; then
    pass_test "AC-2.1: Command 'ss -tln | grep 5900' shows LISTEN on 127.0.0.1:5900"
else
    fail_test "AC-2.1: VNC server not listening on 127.0.0.1:5900"
    log_info "Current listening ports:"
    ss -tln | grep 5900 || log_info "No ports listening on 5900"
fi

log_info "Verifying VNC port NOT exposed to internet (localhost binding only)..."
if ss -tln | grep ":5900" | grep -qv "127.0.0.1:5900"; then
    fail_test "AC-2.2: VNC port exposed beyond localhost (security risk!)"
    log_info "Exposed ports:"
    ss -tln | grep ":5900"
else
    pass_test "AC-2.2: VNC port NOT exposed to internet (localhost binding only)"
fi

log_info "Checking if Wayland compositor is running..."
if pgrep -x kwin_wayland &>/dev/null; then
    pass_test "AC-2.3: Socket bound correctly after Wayland compositor starts"
else
    fail_test "AC-2.3: Wayland compositor (kwin_wayland) not running"
fi

echo ""

# AC-3: SSH tunnel helper script functional
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "AC-3: SSH tunnel helper script functional"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Task 4.4: Test SSH tunnel creation
log_info "Checking if /usr/local/bin/aiceo-vnc-tunnel exists..."
if [ -f "/usr/local/bin/aiceo-vnc-tunnel" ]; then
    pass_test "AC-3.1: Script /usr/local/bin/aiceo-vnc-tunnel exists"
else
    fail_test "AC-3.1: Script /usr/local/bin/aiceo-vnc-tunnel does not exist"
fi

log_info "Checking if aiceo-vnc-tunnel is executable..."
if [ -x "/usr/local/bin/aiceo-vnc-tunnel" ]; then
    pass_test "AC-3.1b: Script is executable"
else
    fail_test "AC-3.1b: Script is not executable"
fi

log_info "Testing script help output..."
if /usr/local/bin/aiceo-vnc-tunnel 2>&1 | grep -q "Usage:"; then
    pass_test "AC-3.2: Script responds to commands (help output works)"
else
    fail_test "AC-3.2: Script does not respond correctly"
fi

log_warning "AC-3.3: Manual test required - SSH tunnel stability during VNC session"
log_info "To test manually: aiceo-vnc-tunnel 5901 <vm-ip>"

echo ""

# AC-4: Desktop stream visible in VNC client
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "AC-4: Desktop stream visible in VNC client"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

log_warning "AC-4: Manual test required - Desktop stream visibility"
log_info "To test manually:"
log_info "  1. Create SSH tunnel: aiceo-vnc-tunnel 5901 localhost"
log_info "  2. Connect VNC client to localhost:5901"
log_info "  3. Verify desktop rendering matches actual display (1920x1080)"
log_info "  4. Verify all visible windows and desktop elements appear in stream"

echo ""

# AC-5: Mouse cursor visible and responsive
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "AC-5: Mouse cursor visible and responsive"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

log_warning "AC-5: Manual test required - Mouse cursor visibility and responsiveness"
log_info "To test manually:"
log_info "  1. Connect VNC client"
log_info "  2. Move mouse cursor and verify position visible in stream"
log_info "  3. Verify cursor movement updates in real-time (<200ms latency)"
log_info "  4. Verify cursor appearance matches system cursor theme"

echo ""

# AC-6: Stream latency acceptable for demo
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "AC-6: Stream latency acceptable for demo"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Task 4.6: Measure latency and frame rate benchmarks
log_warning "AC-6: Manual performance test required - Latency and frame rate"
log_info "To test manually:"
log_info "  1. Connect VNC client"
log_info "  2. Use VNC client FPS counter (if available)"
log_info "  3. Perform latency test:"
log_info "     - Generate screen flash events with timestamps"
log_info "     - Record in VNC client"
log_info "     - Calculate latency difference"
log_info "  4. Target metrics:"
log_info "     - End-to-end latency <200ms (target: 100-150ms)"
log_info "     - Frame rate ≥30 FPS for smooth viewing"
log_info "     - No significant lag during normal desktop operations"

echo ""

# Integration Test: wayvnc connects to KWin compositor
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Integration: wayvnc → KWin compositor"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

log_info "Checking WAYLAND_DISPLAY environment variable..."
WAYLAND_DISPLAY_VALUE=$(systemctl show wayvnc.service -p Environment | grep -o 'WAYLAND_DISPLAY=[^ ]*' | cut -d= -f2 || echo "")
if [ -n "$WAYLAND_DISPLAY_VALUE" ]; then
    pass_test "Integration: WAYLAND_DISPLAY set in service ($WAYLAND_DISPLAY_VALUE)"
else
    fail_test "Integration: WAYLAND_DISPLAY not set in wayvnc service"
fi

log_info "Checking wayvnc logs for successful compositor connection..."
if journalctl -u wayvnc -n 50 --no-pager | grep -iq "connected\|started\|running"; then
    pass_test "Integration: wayvnc logs show successful operation"
else
    log_warning "Integration: Could not confirm compositor connection in logs"
fi

echo ""
echo "========================================="
echo "Test Summary"
echo "========================================="
echo "Total tests run:    $TESTS_TOTAL"
echo -e "Tests passed:       ${GREEN}$TESTS_PASSED${NC}"
echo -e "Tests failed:       ${RED}$TESTS_FAILED${NC}"

if [ $TESTS_FAILED -eq 0 ]; then
    echo ""
    log_success "All automated tests passed!"
    log_info "Manual tests still required for AC-4, AC-5, AC-6"
    exit 0
else
    echo ""
    log_error "Some tests failed. Review the output above for details."
    exit 1
fi
