#!/bin/bash
# Task 3: Configure Wayland session and KWin (AC: #1, #5)
# Configures Plasma workspace, disables screensaver and power management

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

# Task 3: Configure Wayland session and KWin
log_info "━━━ Task 3: Configure Wayland Session and KWin ━━━"

# Verify user 'aiceo' exists
if ! id -u aiceo > /dev/null 2>&1; then
    log_error "User 'aiceo' does not exist. Cannot configure user settings."
    exit 1
fi

# Get aiceo home directory
AICEO_HOME=$(getent passwd aiceo | cut -d: -f6)
if [ -z "${AICEO_HOME}" ]; then
    log_error "Cannot determine home directory for user 'aiceo'"
    exit 1
fi
log_info "User 'aiceo' home directory: ${AICEO_HOME}"

# Subtask 3.1: Create/edit plasma-workspace session config
log_info "Subtask 3.1: Creating Plasma workspace configuration..."

# Create config directories for user aiceo
mkdir -p "${AICEO_HOME}/.config"
mkdir -p "${AICEO_HOME}/.config/plasma-workspace/env"

# Create Wayland session environment file
cat > "${AICEO_HOME}/.config/plasma-workspace/env/wayland.sh" <<'EOF'
#!/bin/bash
# Wayland session environment for AI CEO OS
# Force Wayland for Qt applications
export QT_QPA_PLATFORM=wayland
# Force Wayland for GTK applications
export GDK_BACKEND=wayland
# Enable Wayland for Mozilla applications
export MOZ_ENABLE_WAYLAND=1
EOF

chmod +x "${AICEO_HOME}/.config/plasma-workspace/env/wayland.sh"
log_info "✓ Plasma workspace environment configured"

# Subtask 3.2: Disable screensaver and power management (keep screen always on)
log_info "Subtask 3.2: Disabling screensaver and power management..."

# Disable KDE screen locker
mkdir -p "${AICEO_HOME}/.config"
cat > "${AICEO_HOME}/.config/kscreenlockrc" <<'EOF'
[Daemon]
# Disable screen locking completely for 24/7 agent operation
Autolock=false
LockOnResume=false
Timeout=0

[Greeter]
# No lock screen greeter needed
Enabled=false
EOF

log_info "  ✓ Screen locker disabled (kscreenlockrc)"

# Disable power management and screen blanking
cat > "${AICEO_HOME}/.config/powermanagementprofilesrc" <<'EOF'
[AC][Display]
# Keep display always on (never dim or turn off)
DisplayBrightness=100
DimDisplayIdleTimeoutSec=0
TurnOffDisplayIdleTimeoutSec=0

[AC][SuspendSession]
# Never suspend, hibernate, or lock screen
SuspendType=0
IdleTime=0

[Battery][Display]
# Keep display always on even on battery
DisplayBrightness=100
DimDisplayIdleTimeoutSec=0
TurnOffDisplayIdleTimeoutSec=0

[Battery][SuspendSession]
# Never suspend on battery either
SuspendType=0
IdleTime=0

[LowBattery][Display]
# Even at low battery, keep display on
DisplayBrightness=100
DimDisplayIdleTimeoutSec=0
TurnOffDisplayIdleTimeoutSec=0

[LowBattery][SuspendSession]
SuspendType=0
IdleTime=0
EOF

log_info "  ✓ Power management disabled (powermanagementprofilesrc)"

# Disable screen saver via systemd (additional layer)
mkdir -p /etc/systemd/logind.conf.d
cat > /etc/systemd/logind.conf.d/no-suspend.conf <<'EOF'
[Login]
# Prevent system suspend/hibernate for 24/7 agent operation
HandleSuspendKey=ignore
HandleHibernateKey=ignore
HandleLidSwitch=ignore
IdleAction=ignore
EOF

log_info "  ✓ systemd suspend/hibernate disabled"

# Subtask 3.3: Set $WAYLAND_DISPLAY environment variable verification script
log_info "Subtask 3.3: Creating WAYLAND_DISPLAY verification script..."

mkdir -p "${AICEO_HOME}/.local/bin"
cat > "${AICEO_HOME}/.local/bin/verify-wayland.sh" <<'EOF'
#!/bin/bash
# Verify Wayland session is active
# Used for troubleshooting and automation validation

set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

echo "━━━ Wayland Session Verification ━━━"

# Check if WAYLAND_DISPLAY is set
if [ -n "${WAYLAND_DISPLAY:-}" ]; then
    echo -e "${GREEN}✓${NC} WAYLAND_DISPLAY is set: ${WAYLAND_DISPLAY}"
else
    echo -e "${RED}✗${NC} WAYLAND_DISPLAY is NOT set"
    exit 1
fi

# Check if wayland socket exists
if [ -e "/run/user/$(id -u)/wayland-0" ] || [ -e "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/${WAYLAND_DISPLAY}" ]; then
    echo -e "${GREEN}✓${NC} Wayland socket exists"
else
    echo -e "${RED}✗${NC} Wayland socket not found"
    exit 1
fi

# Check if KWin Wayland compositor is running
if pgrep -x kwin_wayland > /dev/null; then
    echo -e "${GREEN}✓${NC} kwin_wayland process is running"
else
    echo -e "${RED}✗${NC} kwin_wayland process NOT running"
    exit 1
fi

echo -e "${GREEN}━━━ Wayland Session: ACTIVE ━━━${NC}"
exit 0
EOF

chmod +x "${AICEO_HOME}/.local/bin/verify-wayland.sh"
log_info "✓ Wayland verification script created: ~/.local/bin/verify-wayland.sh"

# Set correct ownership for all user configs
log_info "Setting correct ownership for user configs..."
chown -R aiceo:aiceo "${AICEO_HOME}/.config"
chown -R aiceo:aiceo "${AICEO_HOME}/.local"
log_info "✓ Ownership set correctly (aiceo:aiceo)"

# Verification
log_info "Verifying Task 3 configuration..."

VERIFICATION_FAILED=0

# Check files exist
if [ -f "${AICEO_HOME}/.config/plasma-workspace/env/wayland.sh" ]; then
    log_info "  ✓ wayland.sh environment file exists"
else
    log_error "  ✗ wayland.sh environment file NOT found"
    VERIFICATION_FAILED=1
fi

if [ -f "${AICEO_HOME}/.config/kscreenlockrc" ]; then
    log_info "  ✓ kscreenlockrc (screen locker disabled)"
else
    log_error "  ✗ kscreenlockrc NOT found"
    VERIFICATION_FAILED=1
fi

if [ -f "${AICEO_HOME}/.config/powermanagementprofilesrc" ]; then
    log_info "  ✓ powermanagementprofilesrc (power management disabled)"
else
    log_error "  ✗ powermanagementprofilesrc NOT found"
    VERIFICATION_FAILED=1
fi

if [ -f "${AICEO_HOME}/.local/bin/verify-wayland.sh" ]; then
    log_info "  ✓ verify-wayland.sh script created"
else
    log_error "  ✗ verify-wayland.sh script NOT found"
    VERIFICATION_FAILED=1
fi

if [ -f /etc/systemd/logind.conf.d/no-suspend.conf ]; then
    log_info "  ✓ systemd suspend disabled"
else
    log_error "  ✗ systemd suspend config NOT found"
    VERIFICATION_FAILED=1
fi

if [ ${VERIFICATION_FAILED} -eq 0 ]; then
    log_info "✓ All configuration files created successfully"
else
    log_error "⚠ Some configuration files missing"
    exit 1
fi

log_info "━━━ Task 3 Complete: Wayland Session Configured ━━━"
log_info "AC-002-01: Wayland compositor will run on boot"
log_info "AC-002-05: Screensaver and power management disabled"
